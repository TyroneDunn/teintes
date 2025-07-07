module ToneMap.Interpreter.CliOutput.Interpreter where

import ToneMap.Interpreter.Runtime
  ( Runtime(..), WorkerRefs(..) )
import ToneMap.Interpreter.CliOutput.Worker
  ( CliOutputWorker(..)
  , CliOutputWorkerRequest(..)
  , newCliOutputWorker
  )
import ToneMap.Core.App.Domain
  ( Error(..)
  , success
  , failure
  )
import ToneMap.Core.Output.Domain ( View( CliView ) )
import ToneMap.Core.Output.Language.Effect
  ( OutputAssignmentF(..)
  , OutputAssignmentL
  , OutputControlF(..)
  , OutputControlL,
  )
import Control.Concurrent.MVar
  ( newEmptyMVar
  , putMVar
  , tryReadMVar
  , takeMVar
  , tryTakeMVar
  )
import Control.Monad.Free ( foldFree )

runOutputAssignment :: Runtime -> OutputAssignmentL a -> IO a
runOutputAssignment runtime script = foldFree (interpretOutputAssignment runtime) script

interpretOutputAssignment :: Runtime -> OutputAssignmentF a -> IO a
interpretOutputAssignment
  (Runtime eventChan workerRefs)
  (AssignOutput handle next) = do
    eOutputWorker <- newCliOutputWorker handle eventChan
    case eOutputWorker of
      Left err -> do return (next ()) -- TODO - dispatch error event to queue
      Right iw -> do putOutputWorker workerRefs iw
                     return (next ())

putOutputWorker :: WorkerRefs -> CliOutputWorker -> IO ()
putOutputWorker workerRefs outputWorker = do
  let WorkerRefs { wrOutputWorker = owVar } = workerRefs
  mOw <- tryTakeMVar owVar
  case mOw of
    Nothing -> putMVar owVar outputWorker
    Just _  -> do -- TODO - dispatch output worker already exists error event to queue
                  return ()


runOutputControl :: Runtime -> OutputControlL a -> IO a
runOutputControl runtime script
  = foldFree (interpretOutputControl runtime) script
--  = interpretOutputControl runtime script

interpretOutputControl :: Runtime -> OutputControlF a -> IO a
interpretOutputControl
  (Runtime eventChan (WorkerRefs _ outputWorkerRef))
  (PutView (CliView charGrid) next) = do
    mOutputWorker <- tryReadMVar outputWorkerRef
    case mOutputWorker of
      Just (CliOutputWorker _ requestVar)  -> do
        responseVar <- newEmptyMVar
        putMVar requestVar (Display charGrid responseVar)
        result <- takeMVar responseVar
        pure (next ((Right result)))
      Nothing -> pure (next (failure (ResourceNotFound "Output worker not defined.")))

interpretOutputControl
  (Runtime eventChan (WorkerRefs _ outputWorkerRef))
  (PutView _ next)
    = pure (next (failure (InvalidInput "Output worker can only handle CliViews.")))
   -- TODO - Supply expected and actual view information
