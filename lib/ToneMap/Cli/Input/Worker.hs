module ToneMap.Cli.Input.Worker
  ( InputWorker(..)
  , InputWorkerRequest(..)
  , newInputWorker ) where

import ToneMap.Core.App ( Error(..), EventChan, keyPressed, writeChan )
import Control.Concurrent ( ThreadId, forkIO, killThread, threadDelay )
import Control.Concurrent.MVar ( MVar, newEmptyMVar, putMVar, tryReadMVar, tryTakeMVar )
import System.IO ( Handle, BufferMode(NoBuffering), hGetChar, hSetBuffering, hSetEcho )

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
                      putMVar responseVar ()
        Just _  -> -- writeChan eventChan (errorOccurred (InvalidInput "Input worker already listening"))
                      putMVar responseVar ()
      threadDelay throttle
      cont
    Just (StopListening responseVar) -> do
      mEh <- tryTakeMVar kpehVar
      case mEh of
        Just eh -> do stopListening eh
                      putMVar responseVar ()
        Nothing -> do -- writeChan eventChan (errorOccurred (InvalidInput "Input worker not listening"))
                      putMVar responseVar ()
      threadDelay throttle
      cont

data KeyPressEventHandler
  = KeyPressEventHandler { kpehId :: ThreadId }
 
newKeyPressEventHandler :: Handle -> EventChan -> IO KeyPressEventHandler
newKeyPressEventHandler hdl eventChan = do
  hSetBuffering hdl NoBuffering
  hSetEcho hdl False
  threadId <- forkIO listenLoop
  return (KeyPressEventHandler threadId)
  where
    listenLoop :: IO ()
    listenLoop = do
      c <- hGetChar hdl
      writeChan eventChan (keyPressed c)
      -- putStrLn $ "[DEBUG] - Cli.Input.Worker - Key Pressed Event Handler - key pressed: '" ++ [c] ++ "'"
      listenLoop

stopListening :: KeyPressEventHandler -> IO ()
stopListening kpeh = killThread tid
  where tid = kpehId kpeh
