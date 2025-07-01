module ToneMap.Interpreter.Input.Interpreter where

import ToneMap.Interpreter.Runtime ( Runtime )
import ToneMap.Interpreter.Input.Worker ( InputWorker, newInputWorker )
import ToneMap.Core.Input.Language.Effect
import Control.Monad.Free ( foldFree )
import System.IO ( Handle )

runInputDef :: Runtime -> InputDef a -> IO a
runInputDef runtime script =
  foldFree (interpretInputDef runtime) script

interpretInputDef :: Runtime -> InputDef a -> IO a
interpretInputDef
  (Runtime eventChan workerRefs)
  (L.Input handle next) = do
    eInitInputWorkerResult <- newInputWorker handle eventChan
    case eInitInputWorkerResult of
      Left err -> do -- TODO - dispatch init iw failure error event to queue
                     return ()
      Right iw -> putInputWorker workerRefs iw

-- TODO - Define input source control interpretation
--          aka start and stop listening

putInputWorker :: WorkerRefs -> InputWorker -> IO ()
putInputWorker workerRefs inputWorker = do
  let WorkerRefs { wrInputWorker = iwVar } = workerRefs
  miw <- tryTakeMVar iwVar
  case miw of
    Nothing -> putMVar iwVar iw
    Just _  -> do -- TODO - dispatch iw already exists error event to queue
                  return ()
