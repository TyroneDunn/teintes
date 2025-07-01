module ToneMap.Interpreter.Input.Interpreter where

import ToneMap.Core.Input.Language
import Control.Monad.Free ( foldFree )
import System.IO ( Handle )

runInputDef :: Runtime -> InputDef a -> IO a
runInputDef runtime script =
  foldFree (interpretInputDef runtime) script

interpretInputDef :: Runtime -> InputDef a -> IO a
interpretInputDef
  (Runtime eventChan workerRefs)
  (L.Input handle next) = do
    eInitInputWorkerResult <- newInputWorker handle eventChan
    case eInitInputWorkerResult of
      Left err -> do -- TODO - dispatch init iw failure error event to queue
                     return ()
      Right iw -> putInputWorker workerRefs iw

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

putInputWorker :: WorkerRefs -> InputWorker -> IO ()
putInputWorker workerRefs inputWorker = do
  let WorkerRefs { wrInputWorker = iwVar } = workerRefs
  miw <- tryTakeMVar iwVar
  case miw of
    Nothing -> putMVar iwVar iw
    Just _  -> do -- TODO - dispatch iw already exists error event to queue
                  return ()


-- TODO - Define input source control interpretation
--          aka start and stop listening
