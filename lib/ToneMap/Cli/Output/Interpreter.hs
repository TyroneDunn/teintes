module ToneMap.Cli.Output.Interpreter where

import ToneMap.Cli.Runtime ( Runtime(..), WorkerRefs(..) )
import ToneMap.Cli.Output.Worker
  ( OutputWorker(..), OutputWorkerRequest(..), newOutputWorker )
import ToneMap.Core.App.Domain ( Error(..) , failure )
import ToneMap.Core.Output.Domain ( View( CliView ) )
import ToneMap.Core.Output.Language.Effect
  ( OutputAssignmentF(..)
  , OutputAssignmentL
  , OutputControlF(..)
  , OutputControlL )
import Control.Concurrent.MVar
  ( newEmptyMVar
  , putMVar
  , tryReadMVar
  , takeMVar
  , tryTakeMVar )
import Control.Monad.Free ( foldFree )

interpretOutputAssignmentL :: Runtime -> OutputAssignmentL a -> IO a
interpretOutputAssignmentL runtime script
  = foldFree (interpretOutputAssignmentF runtime) script

interpretOutputAssignmentF :: Runtime -> OutputAssignmentF a -> IO a
interpretOutputAssignmentF
  (Runtime eventChan workerRefs)
  (AssignOutput handle next) = do
    eOutputWorker <- newOutputWorker handle eventChan
    case eOutputWorker of
      Left _err -> do return (next ()) -- TODO - dispatch error event to queue
      Right iw  -> do putOutputWorker workerRefs iw
                      return (next ())

putOutputWorker :: WorkerRefs -> OutputWorker -> IO ()
putOutputWorker workerRefs outputWorker = do
  let WorkerRefs { wrOutputWorker = owVar } = workerRefs
  mOw <- tryTakeMVar owVar
  case mOw of
    Nothing -> putMVar owVar outputWorker
    Just _  -> do -- TODO - dispatch output worker already exists error event to queue
                  return ()


interpretOutputControlL :: Runtime -> OutputControlL a -> IO a
interpretOutputControlL runtime script
  = foldFree (interpretOutputControlF runtime) script

interpretOutputControlF :: Runtime -> OutputControlF a -> IO a
interpretOutputControlF
  (Runtime _eventChan (WorkerRefs _ outputWorkerRef))
  (PutView (CliView charGrid) next) = do
    mOutputWorker <- tryReadMVar outputWorkerRef
    case mOutputWorker of
      Just (OutputWorker _ requestVar)  -> do
        responseVar <- newEmptyMVar
        putMVar requestVar (Display charGrid responseVar)
        result <- takeMVar responseVar
        pure (next ((Right result)))
      Nothing -> pure (next (failure (ResourceNotFound "Output worker not defined.")))
