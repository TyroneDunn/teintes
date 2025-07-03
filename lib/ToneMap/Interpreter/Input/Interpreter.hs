module ToneMap.Interpreter.Input.Interpreter where

import ToneMap.Interpreter.Runtime
  ( Runtime(..)
  , WorkerRefs(..)
  )
import ToneMap.Interpreter.Input.Worker
  ( InputWorker(..)
  , InputWorkerRequest(..)
  , newInputWorker
  )
import ToneMap.Core.App.Domain ( Error(..), failure )
import qualified ToneMap.Core.Input.Language.Effect as L
import Control.Concurrent.MVar
  ( newEmptyMVar
  , putMVar
  , tryReadMVar
  , takeMVar
  , tryTakeMVar
  )
import Control.Monad.Free ( foldFree )

runInputDefinition :: Runtime -> L.InputDefinition a -> IO a
runInputDefinition runtime script
  = foldFree (interpretInputDefinition runtime) script

interpretInputDefinition :: Runtime -> L.DefineInput a -> IO a
interpretInputDefinition
  (Runtime eventChan workerRefs)
  (L.DefineInput handle next) = do
    eInputWorker <- newInputWorker handle eventChan
    case eInputWorker of
      Right iw -> do putInputWorker workerRefs iw
                     return (next ())
      Left err -> do -- TODO - dispatch init iw failure error event to queue
                     return (next ())

putInputWorker :: WorkerRefs -> InputWorker -> IO ()
putInputWorker workerRefs inputWorker = do
  let WorkerRefs { wrInputWorker = iwRefVar } = workerRefs
  mIwRef <- tryTakeMVar iwRefVar
  case mIwRef of
    Nothing -> putMVar iwRefVar inputWorker
    Just _  -> do -- TODO - dispatch iw already exists error event to queue
                  return ()


-- TODO - Define input source control interpretation
--          ie. start and stop listening
runInputControl :: Runtime -> L.InputControl a -> IO a
runInputControl runtime script
  = foldFree (interpretInputControl runtime) script

interpretInputControl :: Runtime -> L.ControlInput a -> IO a
interpretInputControl
  (Runtime eventChan (WorkerRefs inputWorkerRef _))
  (L.StartListening next) = do
    mInputWorker <- tryReadMVar inputWorkerRef
    case mInputWorker of
      Just (InputWorker _ requestVar)  -> do
        responseVar <- newEmptyMVar
        putMVar requestVar (StartListening responseVar)
        result <- takeMVar responseVar
     -- TODO - put result in event queue
        pure (next (Right result))
      Nothing -> pure (next (failure (ResourceNotFound "Input worker not defined.")))

interpretInputControl
  (Runtime eventChan (WorkerRefs inputWorkerRef _))
  (L.StopListening next) = do
    mInputWorker <- tryReadMVar inputWorkerRef
    case mInputWorker of
      Just (InputWorker _ requestVar)  -> do
        responseVar <- newEmptyMVar
        putMVar requestVar (StopListening responseVar)
        result <- takeMVar responseVar
     -- TODO - put result in event queue
        pure (next (Right result))
      Nothing -> pure (next (failure (ResourceNotFound "Input worker not defined.")))
