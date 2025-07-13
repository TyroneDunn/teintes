module ToneMap.Cli.Input.Worker
  ( InputWorker(..)
  , InputWorkerRequest(..)
  , newInputWorker ) where

import ToneMap.Core.App ( Error(..), EventChan, errorOccurred, keyPressed, writeChan )
import Control.Concurrent ( ThreadId, forkIO, killThread, threadDelay )
import Control.Concurrent.MVar ( MVar, newEmptyMVar, putMVar, tryReadMVar, tryTakeMVar )
import System.IO ( Handle, BufferMode(NoBuffering), hGetChar, hSetBuffering, hSetEcho )

data InputWorker
  = InputWorker { iwThreadId   :: ThreadId
                , iwRequestVar :: MVar InputWorkerRequest }

data InputWorkerRequest
  = StartListeningRequest StartListeningResponse
  | StopListeningRequest StopListeningResponse

type StartListeningResponse = MVar ()
type StopListeningResponse  = MVar ()


-- TODO - Improve IO exception error handling
--      - Improve function naming
newInputWorker :: Handle -> EventChan -> IO (Either Error InputWorker) 
newInputWorker handle eventChan = do
  requestMVar <- newEmptyMVar
  kpsMVar <- newEmptyMVar
  threadId <- forkIO (runInputWorker handle requestMVar eventChan kpsMVar)
  return (Right (InputWorker threadId requestMVar))

runInputWorker :: Handle -> MVar InputWorkerRequest -> EventChan -> MVar Stream -> IO ()
runInputWorker handle requestMVar eventChan kpsMVar = do
  mRequest <- tryTakeMVar requestMVar
  case mRequest of
    Just req -> do handleInputWorkerRequest req handle eventChan kpsMVar
                   continue
    Nothing  -> continue
  where
    continue = do threadDelay 1000
                  runInputWorker handle requestMVar eventChan kpsMVar

handleInputWorkerRequest :: InputWorkerRequest -> Handle -> EventChan -> MVar Stream -> IO ()
handleInputWorkerRequest (StartListeningRequest responseMVar) handle eventChan kpsMVar = do
  ms <- tryReadMVar kpsMVar
  case ms of
    Nothing -> do
      keyPressStream <- newKeyPressStream handle eventChan
      putMVar kpsMVar keyPressStream
      -- TODO - Dispatch started listening event
      putMVar responseMVar ()
    Just _ -> do
      writeChan eventChan (errorOccurred (InvalidInput "Input stream active"))
      putMVar responseMVar ()

handleInputWorkerRequest (StopListeningRequest responseMVar) _ eventChan kpsMVar = do
  ms <- tryTakeMVar kpsMVar
  case ms of
    Just s  -> do 
      killStream s
      -- TODO - Dispatch stopped listening event
      putMVar responseMVar ()
    Nothing -> do
      writeChan eventChan (errorOccurred (InvalidInput "Input stream inactive"))
      putMVar responseMVar ()


-- Stream Data
data Stream = Stream { sId :: ThreadId }
  deriving (Eq,Ord)

newKeyPressStream :: Handle -> EventChan -> IO Stream
newKeyPressStream handle eventChan = do
  hSetBuffering handle NoBuffering
  hSetEcho handle False
  tid <- forkIO listenLoop
  return (Stream tid)
  where
    listenLoop = do
      c <- hGetChar handle
      writeChan eventChan (keyPressed c)
      putStrLn ("[DEBUG] - Cli.Input.Worker - Key Pressed Event Stream - '" ++ [c] ++ "'")
      listenLoop

killStream :: Stream -> IO ()
killStream = killThread . sId
