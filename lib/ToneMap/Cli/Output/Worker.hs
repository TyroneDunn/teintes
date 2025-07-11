module ToneMap.Cli.Output.Worker where

import ToneMap.Cli.EventChan ( EventChan )
import ToneMap.Core.App.Domain ( Error )
import ToneMap.Core.Output.Domain.Pos ( Pos )
import ToneMap.Core.Output.Domain.CharGrid ( CharGrid, empty, diff )
import Control.Concurrent ( ThreadId, forkIO, threadDelay )
import Control.Concurrent.MVar ( MVar, newEmptyMVar, tryTakeMVar, putMVar )
import System.IO ( Handle )

data OutputWorker = OutputWorker
  { iwThreadId   :: ThreadId
  , iwRequestVar :: MVar OutputWorkerRequest
  }

data OutputWorkerRequest
  = Display CharGrid DisplayResponse

type DisplayResponse = MVar ()

newOutputWorker
  :: Handle
  -> EventChan
  -> IO (Either Error CliOutputWorker) 
newOutputWorker hdl eventChan = do
  requestVar <- newEmptyMVar
  threadId   <- forkIO $ runOutputWorker
                           hdl
                           requestVar
                           eventChan
                           empty
  pure (Right (OutputWorker threadId requestVar))

runOutputWorker
  :: Handle
  -> MVar OutputWorkerRequest
  -> EventChan
  -> CharGrid
  -> IO ()
runOutputWorker hdl requestVar eventChan oldChars = do
  let throttle = 1000
  mRequest <- tryTakeMVar requestVar
  case mRequest of
    Nothing -> do
      threadDelay throttle
      runOutputWorker hdl requestVar eventChan oldChars
    Just (Display chars responseVar) -> do
      let charsDiff = diff oldChars chars :: [(Pos,Char)]
      putChars charsDiff -- TODO - Improve naming of charsDiff value
      putMVar responseVar ()
      runOutputWorker hdl requestVar eventChan chars
{-    TODO - 
    ✓ 1. Calculate difference between new and old char grid  
      2. Put new chars in buffer at the correct position
      3. (Optional) Write a render success event
-}

 -- TODO - define putChars logic
putChars :: [(Pos,Char)] -> IO ()
putChars ((_,c):_) = putChar c
