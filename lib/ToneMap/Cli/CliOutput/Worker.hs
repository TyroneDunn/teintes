module ToneMap.Interpreter.CliOutput.Worker where

import ToneMap.Interpreter.EventChan ( EventChan )
import ToneMap.Core.App.Domain ( Error )
import Control.Concurrent ( ThreadId, forkIO, killThread, threadDelay )
import Control.Concurrent.Chan ( writeChan )
import Control.Concurrent.MVar ( MVar, newEmptyMVar, tryTakeMVar, putMVar )
import Control.Monad.Free ( foldFree )
import System.IO ( Handle, hGetChar, hFlush )

import ToneMap.Core.Output.Domain.Pos ( Pos )
import ToneMap.Core.Output.Domain.CharGrid ( CharGrid, empty, diff )

data CliOutputWorker = CliOutputWorker
  { iwThreadId   :: ThreadId
  , iwRequestVar :: MVar CliOutputWorkerRequest
  }

data CliOutputWorkerRequest
  = Display CharGrid DisplayResponse

type DisplayResponse = MVar ()


newCliOutputWorker
  :: Handle
  -> EventChan
  -> IO (Either Error CliOutputWorker) 
newCliOutputWorker hdl eventChan = do
  requestVar <- newEmptyMVar
  threadId   <- forkIO $ runCliOutputWorker
                           hdl
                           requestVar
                           eventChan
                           empty
  pure (Right (CliOutputWorker threadId requestVar))

runCliOutputWorker
  :: Handle
  -> MVar CliOutputWorkerRequest
  -> EventChan
  -> CharGrid
  -> IO ()
runCliOutputWorker hdl requestVar eventChan oldChars = do
  let throttle = 1000

  mRequest <- tryTakeMVar requestVar
  case mRequest of
    Nothing -> do
      threadDelay throttle
      runCliOutputWorker hdl requestVar eventChan oldChars
    Just (Display chars responseVar) -> do
      let charsDiff = diff oldChars chars :: [(Pos,Char)]
      putChars charsDiff -- TODO - Improve naming of charsDiff value
      putMVar responseVar ()
      runCliOutputWorker hdl requestVar eventChan chars
{-    TODO - 
    ✓ 1. Calculate difference between new and old char grid  
      2. Put new chars in buffer at the correct position
      3. (Optional) Write a render success event
-}

 -- TODO - define putChars logic
putChars :: [(Pos,Char)] -> IO ()
putChars ((_,c):_) = putChar c
