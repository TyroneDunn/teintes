module ToneMap.Cli.Runtime ( Runtime(..), WorkerRefs(..), newRuntime ) where

import ToneMap.Core.App ( EventChan, newChan )
import ToneMap.Cli.Input.Worker ( InputWorker )
import Control.Concurrent.MVar ( MVar, newEmptyMVar )

data Runtime = Runtime { rtEventChan  :: EventChan
                       , rtWorkerRefs :: WorkerRefs }

data WorkerRefs
  =  WorkerRefs { wrInputWorker :: MVar InputWorker }
--              , wrOutputWorker :: MVar OutputWorker
--              , wrColoursStoreWorker :: MVar ColoursStoreWorkerRef
--              , wrMixturesStoreWorker :: MVar MixturesStoreWorkerRef
--              , wrPigmentsStoreWorker :: MVar PigmentsStoreWorkerRef

newRuntime :: IO Runtime
newRuntime = do
  eventChan <- newChan
  inputWorkerMVar <- newEmptyMVar
  let workerRefs = WorkerRefs inputWorkerMVar
      runtime = Runtime eventChan workerRefs
  pure runtime
