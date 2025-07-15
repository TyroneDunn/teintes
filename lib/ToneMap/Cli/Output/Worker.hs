module ToneMap.Cli.Output.Worker where

import ToneMap.Core.App ( EventChan )
import ToneMap.Core.Output.Domain.CharGrid ( CharGrid, empty, diff )
import ToneMap.Cli.Output.IO ( hClear, hPutPositionMap )
import Control.Concurrent ( ThreadId, forkIO, threadDelay )
import Control.Concurrent.MVar ( MVar, newEmptyMVar, tryTakeMVar, putMVar )
import System.IO ( Handle )

data OutputWorker
  = OutputWorker { owThreadId    :: ThreadId
                 , owRequestMVar :: MVar OutputWorkerRequest }

data OutputWorkerRequest
  = DisplayRequest CharGrid DisplayResponse

type DisplayResponse = MVar ()


newOutputWorker :: Handle -> EventChan -> IO OutputWorker 
newOutputWorker handle eventChan = do
  requestMVar <- newEmptyMVar
  hClear handle
  threadId <- forkIO (runOutputWorker handle requestMVar eventChan empty)
  pure (OutputWorker threadId requestMVar)

runOutputWorker :: Handle -> MVar OutputWorkerRequest -> EventChan -> CharGrid -> IO ()
runOutputWorker handle requestMVar eventChan oldCharGrid = do
  mRequest <- tryTakeMVar requestMVar
  case mRequest of
    Nothing -> continue oldCharGrid
    Just (DisplayRequest charGrid responseMVar) -> do
      hPutPositionMap handle (diff oldCharGrid charGrid)
      putMVar responseMVar ()
      continue charGrid
  where
    continue charGrid' = do threadDelay 1667
                            runOutputWorker handle requestMVar eventChan charGrid'
