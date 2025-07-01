{-# LANGUAGE GADTs #-}
module ToneMap.Interpreter.Control
  ( Interpreter
  , startInterpreter
  , interpret
  , stopInterpreter
  ) where

import ToneMap.Interpreter.Runtime
import ToneMap.Interpreter.App.Interpreter
import ToneMap.Core.App.Language.Effect
import ToneMap.Core.App.Language.Event
import Control.Concurrent
  ( ThreadId
  , forkIO
  , killThread
  , threadDelay
  )
import Control.Concurrent.MVar
  ( MVar, newEmptyMVar, takeMVar, tryTakeMVar, putMVar )

data Interpreter = Interpreter
  { irThreadId   :: ThreadId
  , irRequestVar :: MVar InterpreterRequest
  }

data InterpreterRequest
  = forall a. Interpret (Effect a) (InterpretResult a)

newtype InterpretResult a = InterpretResult (MVar a)

startInterpreter :: Runtime -> IO Interpreter
startInterpreter runtime = do
  requestVar <- newEmptyMVar
  threadId   <- forkIO (interpreterWorker runtime requestVar)
  pure (Interpreter threadId requestVar)

interpreterWorker :: Runtime -> MVar InterpreterRequest -> IO ()
interpreterWorker runtime requestVar = do
  let throttle = 1000
  mRequest <- tryTakeMVar requestVar
  case mRequest of
    Just (Interpret script (InterpretResult resultVar)) -> do
      res <- interpretScript runtime script
      putMVar resultVar res
      threadDelay throttle
      interpreterWorker runtime requestVar
    Nothing -> do
      threadDelay throttle
      interpreterWorker runtime requestVar

interpret :: Interpreter -> Effect a -> IO a
interpret (Interpreter _ requestVar) script = do
  resultVar <- newEmptyMVar
  let interpretResult = InterpretResult resultVar
  putMVar requestVar (Interpret script interpretResult)
  result <- takeMVar resultVar
  pure result

stopInterpreter :: Interpreter -> Runtime -> IO ()
stopInterpreter
  (Interpreter interpreterThreadId _)
  runtime
  = do
      killThread interpreterThreadId
      -- TODO - Stop all runtime worker threads
      pure ()
