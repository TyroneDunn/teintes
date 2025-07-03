module ToneMap.Interpreter.CliOutput.Interpreter where

import ToneMap.Interpreter.Runtime
  ( Runtime(..), WorkerRefs(..) )
import ToneMap.Interpreter.CliOutput.Worker
  ( CliOutputWorker, newCliOutputWorker )
import ToneMap.Core.Output.Language.Effect
import Control.Concurrent.MVar
  ( tryTakeMVar, putMVar )
import Control.Monad.Free ( foldFree )

runOutputDefinition :: Runtime -> OutputDefinition a -> IO a
runOutputDefinition runtime script =
  foldFree (interpretOutputDefinition runtime) script

interpretOutputDefinition :: Runtime -> DefineOutput a -> IO a
interpretOutputDefinition
  (Runtime eventChan workerRefs)
  (DefineOutput handle next) = do
    eOutputWorker <- newCliOutputWorker handle eventChan
    case eOutputWorker of
      Left err -> do return (next ()) -- TODO - dispatch error event to queue
      Right iw -> do putOutputWorker workerRefs iw
                     return (next ())

-- TODO - Define input source control interpretation
--          aka start and stop listening

putOutputWorker :: WorkerRefs -> CliOutputWorker -> IO ()
putOutputWorker workerRefs outputWorker = do
  let WorkerRefs { wrOutputWorker = owVar } = workerRefs
  mOw <- tryTakeMVar owVar
  case mOw of
    Nothing -> putMVar owVar outputWorker
    Just _  -> do -- TODO - dispatch output worker already exists error event to queue
                  return ()
