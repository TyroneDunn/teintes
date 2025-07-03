module ToneMap.Interpreter.Runtime
  ( Runtime(..)
  , WorkerRefs(..)
  , newRuntime
  ) where

import ToneMap.Interpreter.EventChan ( EventChan )
import ToneMap.Interpreter.Input.Worker ( InputWorker )
import ToneMap.Interpreter.CliOutput.Worker ( CliOutputWorker )
import Control.Concurrent.MVar ( MVar, newEmptyMVar )
import Control.Concurrent.Chan ( newChan )

data Runtime = Runtime
  { rtEventChan         :: EventChan
  , rtWorkerRefs        :: WorkerRefs
  }

newRuntime :: IO Runtime
newRuntime = do
  eventChan <- newChan
  inputWorkerVar  <- newEmptyMVar
  outputWorkerVar <- newEmptyMVar
  let workerRefs = WorkerRefs
                     inputWorkerVar
                     outputWorkerVar
  pure (Runtime eventChan workerRefs)

data WorkerRefs = WorkerRefs
  { wrInputWorker  :: MVar InputWorker
  , wrOutputWorker :: MVar CliOutputWorker
--  , wrColoursStoreWorker  :: MVar ColoursStoreWorkerRef
--  , wrMixturesStoreWorker :: MVar MixturesStoreWorkerRef
--  , wrPigmentsStoreWorker :: MVar PigmentsStoreWorkerRef
  }
