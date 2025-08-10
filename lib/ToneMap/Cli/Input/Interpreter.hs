module ToneMap.Cli.Input.Interpreter where

import ToneMap.Cli.Runtime ( Runtime(..), WorkerRefs(..) )
import ToneMap.Cli.Input.Worker ( InputWorker(..), InputWorkerRequest(..), newInputWorker )
import qualified ToneMap.Core.Input.Language.Effect as L
import Control.Concurrent.MVar ( newEmptyMVar, putMVar, tryReadMVar, takeMVar, tryTakeMVar )
import Control.Monad.Free ( foldFree )

interpretInputAssignmentL :: Runtime -> L.InputAssignmentL a -> IO a
interpretInputAssignmentL runtime script = foldFree (interpretInputAssignmentF runtime) script

interpretInputAssignmentF :: Runtime -> L.InputAssignmentF a -> IO a
interpretInputAssignmentF
  (Runtime eventChan workerRefs)
  (L.AssignInput handle next) = do
    -- TODO - Ensure worker not already assigned before creating a new worker
    putStrLn ("[DEBUG] - Cli.Input.Interpreter - Assign Input")
    eInputWorker <- newInputWorker handle eventChan
    case eInputWorker of
      Right iw -> do putInputWorker workerRefs iw
                     pure (next ())
      Left _err -> do -- TODO - dispatch init iw failure error event to queue
                     pure (next ())

putInputWorker :: WorkerRefs -> InputWorker -> IO ()
putInputWorker workerRefs inputWorker = do
  let WorkerRefs { wrInputWorker = iwRefVar } = workerRefs
  mIwRef <- tryTakeMVar iwRefVar
  case mIwRef of
    Nothing -> putMVar iwRefVar inputWorker
    Just _  -> do -- TODO - dispatch iw already exists error event to queue
                  pure ()


interpretInputControlL :: Runtime -> L.InputControlL a -> IO a
interpretInputControlL runtime script
  = foldFree (interpretInputControlF runtime) script

interpretInputControlF :: Runtime -> L.InputControlF a -> IO a
interpretInputControlF
  (Runtime _eventChan (WorkerRefs inputWorkerRef)) -- TODO - Replace signature level destructuring with inline destructuring
  (L.StartListening next) = do
    mInputWorker <- tryReadMVar inputWorkerRef
    case mInputWorker of
      Just (InputWorker _ requestVar)  -> do
        responseVar <- newEmptyMVar
        putMVar requestVar (StartListeningRequest responseVar)
        result <- takeMVar responseVar
     -- TODO - Put result in event queue
        pure (next result)
      Nothing -> pure (next ())
              -- TODO - Dispatch Input worker failed assignment error

interpretInputControlF runtime (L.StopListening next) = do
  let Runtime { rtWorkerRefs = workerRefs } = runtime
      WorkerRefs { wrInputWorker = iwRefVar } = workerRefs
        
  mInputWorker <- tryReadMVar iwRefVar
  case mInputWorker of
    Just (InputWorker _ requestVar)  -> do
      responseVar <- newEmptyMVar
      putMVar requestVar (StopListeningRequest responseVar)
      result <- takeMVar responseVar
      pure (next result)
    Nothing -> pure (next ())
            -- TODO - Dispatch Input worker failed termination error
