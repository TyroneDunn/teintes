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
  ( MVar
  , newEmptyMVar
  , putMVar
  , tryReadMVar
  , takeMVar
  , tryTakeMVar )
import Control.Monad.Free ( foldFree )
import Control.Concurrent ( ThreadId )

interpretOutputAssignmentL :: Runtime -> OutputAssignmentL a -> IO a
interpretOutputAssignmentL runtime script
  = foldFree (interpretOutputAssignmentF runtime) script

interpretOutputAssignmentF :: Runtime -> OutputAssignmentF a -> IO a
interpretOutputAssignmentF
  (Runtime eventChan workerRefs)
  (AssignOutput handle next) = do
    outputWorker <- newOutputWorker handle eventChan
    assignOutputWorker workerRefs outputWorker
    pure (next ())

assignOutputWorker :: WorkerRefs -> OutputWorker -> IO ()
assignOutputWorker workerRefs outputWorker = do
  let WorkerRefs { wrOutputWorker = outputWorkerRefMVar } = workerRefs
  mWorker <- tryTakeMVar outputWorkerRefMVar
  case mWorker of
    Nothing -> putMVar outputWorkerRefMVar outputWorker
    Just _  -> pure ()  -- TODO - Dispatch output worker already assigned error event to queue


interpretOutputControlL :: Runtime -> OutputControlL a -> IO a
interpretOutputControlL runtime script
  = foldFree (interpretOutputControlF runtime) script

interpretOutputControlF :: Runtime -> OutputControlF a -> IO a
interpretOutputControlF runtime (PutView (CliView charGrid) next) = do
  let Runtime    { rtWorkerRefs   = workerRefs }      = runtime
      WorkerRefs { wrOutputWorker = outputWorkerRef } = workerRefs
  mOutputWorker <- tryReadMVar outputWorkerRef
  case mOutputWorker of
    Just outputWorker -> do
      let OutputWorker { owRequestMVar = requestMVar } = outputWorker
      responseMVar <- newEmptyMVar
      putMVar requestMVar (DisplayRequest charGrid responseMVar)
      result <- takeMVar responseMVar
      pure (next ())
    Nothing -> pure (next ()) -- TODO - Dispatch output worker doesn't exist error to event queue
