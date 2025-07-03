module ToneMap.Interpreter.Input.Interpreter where

import ToneMap.Interpreter.Runtime ( Runtime(..), WorkerRefs(..) )
import ToneMap.Interpreter.Input.Worker ( InputWorker, newInputWorker )
import ToneMap.Core.Input.Language.Effect
import Control.Concurrent.MVar ( tryTakeMVar, putMVar )
import Control.Monad.Free ( foldFree )
import System.IO ( Handle )

runInputDefinition :: Runtime -> InputDefinition a -> IO a
runInputDefinition runtime script =
  foldFree (interpretInputDefinition runtime) script

interpretInputDefinition :: Runtime -> DefineInput a -> IO a
interpretInputDefinition
  (Runtime eventChan workerRefs)
  (DefineInput handle next) = do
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
