module ToneMap.Interpreter.Input.Worker
  ( InputWorker(..), InputWorkerRequest(..), newInputWorker ) where

import ToneMap.Interpreter.EventChan ( EventChan )
import ToneMap.Core.App.Domain ( Error(..) )
-- import ToneMap.Core.App.Language.Event ( keyPressed, putError )
import ToneMap.Core.App.Language.Event ( errorOccurred )
import Control.Concurrent ( ThreadId, forkIO, killThread, threadDelay )
import Control.Concurrent.Chan ( writeChan )
import Control.Concurrent.MVar ( MVar, newEmptyMVar, putMVar, tryReadMVar, tryTakeMVar )
import Control.Monad.Free ( foldFree )
import System.IO ( Handle, hGetChar )

data InputWorker = InputWorker
  { iwThreadId   :: ThreadId
  , iwRequestVar :: MVar InputWorkerRequest
  }

data InputWorkerRequest
  = StartListening StartListeningResponse
  | StopListening StopListeningResponse

type StartListeningResponse = MVar ()
type StopListeningResponse  = MVar ()


-- TODO - add io exception error handling
newInputWorker :: Handle -> EventChan -> IO (Either Error InputWorker) 
newInputWorker hdl eventChan = do
  requestVar <- newEmptyMVar
  kpehVar    <- newEmptyMVar
  threadId   <- forkIO (runInputWorker hdl requestVar eventChan kpehVar)
  let iw = InputWorker threadId requestVar
  pure (Right iw)

runInputWorker
  :: Handle
  -> MVar InputWorkerRequest
  -> EventChan
  -> MVar KeyPressEventHandler
  -> IO ()
runInputWorker hdl requestVar eventChan kpehVar = do
  let throttle = 1000
  let cont = runInputWorker hdl requestVar eventChan kpehVar

  mRequest <- tryTakeMVar requestVar
  case mRequest of
    Nothing -> do
      threadDelay throttle
      cont
    Just (StartListening responseVar) -> do
      mEh <- tryReadMVar kpehVar
      case mEh of
        Nothing -> do keyPressEventHandler <- newKeyPressEventHandler hdl eventChan
                      putMVar kpehVar keyPressEventHandler
        Just _  -> -- writeChan eventChan (errorOccurred (InvalidInput "Input worker already listening"))
                   return ()
      threadDelay throttle
      cont
    Just (StopListening responseVar) -> do
      mEh <- tryTakeMVar kpehVar
      case mEh of
        Just eh -> stopListening eh
        Nothing -> -- writeChan eventChan (errorOccurred (InvalidInput "Input worker not listening"))
                      return ()
      threadDelay throttle
      cont

data KeyPressEventHandler = KeyPressEventHandler
  { threadId :: ThreadId }

newKeyPressEventHandler hdl eventChan = do
  threadId <- forkIO (listenLoop hdl eventChan)
  return (KeyPressEventHandler threadId)
  where
    listenLoop :: Handle -> EventChan -> IO ()
    listenLoop hdl eventChan = do
      c <- hGetChar hdl
--      writeChan eventChan (keyPressed c)
      putStrLn $ "[MOCK] - key pressesed: " ++ [c]
      listenLoop hdl eventChan

stopListening kpeh = killThread tid
  where tid = threadId kpeh
