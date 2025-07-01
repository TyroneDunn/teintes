module ToneMap.CLI.Runtime
  ( Runtime, newRuntime) where

import ToneMap.CLI.Pigments.Worker
import Control.Concurrent ( ThreadId )
import Control.Concurrent.MVar ( MVar )
import Control.Concurrent.Chan ( Chan )

data Runtime = Runtime
  { rtMasterIpr  :: MVar ThreadId
  , rtEventChan  :: Chan () -- TODO - replace unit with app event type
  , rtWorkerRefs :: WorkerRefs
  }

newRuntime :: IO Runtime
newRuntime = do
  threadIdVar <- newEmptyMVar
  eventChan <- newChan
  let workerRefs = WorkerRefs
                     newEmptyMVar
                     newEmptyMVar
                     newEmptyMVar
                     newEmptyMVar
                     newEmptyMVar
  pure (Runtime threadIdVar eventChan workerRefs)

data WorkerRefs = WorkerRefs
  { inputWorker            :: MVar InputWorkerRef
  , rendererWorker         :: MVar RendererWorkerRef
  , coloursStoreWorkerRef  :: MVar ColoursStoreWorkerRef
  , mixturesStoreWorkerRef :: MVar MixturesStoreWorkerRef
  , pigmentsStoreWorkerRef :: MVar PigmentsStoreWorkerRef
  }
