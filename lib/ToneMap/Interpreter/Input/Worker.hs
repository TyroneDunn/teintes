module ToneMap.Interpreter.Input.Worker
  ( InputWorker, InputWorkerRequest, newInputWorker ) where

import ToneMap.Interpreter.Runtime ( Runtime )
import ToneMap.Core.App.Domain ( Error )
import ToneMap.Core.Input.Language.Effect
import Control.Monad.Free ( foldFree )
import System.IO ( Handle )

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
   {- TODO
      mEh <- tryReadMVar kpehVar
      case mEh of
        Nothing -> putMVar kpehVar (newKeyPressEventHandler hdl eventChan)
        Just _  -> putChan eventChan (Error (AlreadyListening))
   -}
      threadDelay throttle
      cont
    Just (StopListening responseVar) -> do
   {- TODO
      mEh <- tryTakeMVar kpehVar
      case mEh of
        Just eh -> stopListening eh
        Nothing -> putChan eventChan (Error (NotListeningToInput))
   -}
      threadDelay throttle
      cont

data KeyPressEventHandler = KeyPressEventHandler
  { threadId :: ThreadId }

newKeyPressEventHandler hdl eventChan = do
  threadId <- forkIO (listenLoop hdl eventChan)
  return (KeyPressEventHandler threadId)
  where
    listenLoop hdl eventChan = do
      c <- hGetChar hdl
      writeChan eventChan (KeyPressedEvent c)
      listenLoop

stopListening kpeh = killThread tid
  where tid = threadId kpeh
