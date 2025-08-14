module Teintes.Cli.Runtime ( Runtime(..), WorkerRefs(..), newRuntime ) where

import Teintes.Core.App ( EventChan, newChan )
import Control.Concurrent.MVar ( MVar, newEmptyMVar )

data Runtime = Runtime { rtEventChan  :: EventChan
                       , rtWorkerRefs :: WorkerRefs }

data WorkerRefs
  =  WorkerRefs --{ wrInputWorker :: MVar InputWorker }
--              , wrOutputWorker :: MVar OutputWorker
--              , wrColoursStoreWorker :: MVar ColoursStoreWorkerRef
--              , wrMixturesStoreWorker :: MVar MixturesStoreWorkerRef
--              , wrPigmentsStoreWorker :: MVar PigmentsStoreWorkerRef

newRuntime :: IO Runtime
newRuntime = do
  eventChan <- newChan
  let workerRefs = WorkerRefs
      runtime = Runtime eventChan workerRefs
  pure runtime
