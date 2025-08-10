module ToneMap.Cli.UI.Interpreter where

import ToneMap.Cli.Runtime ( Runtime(..) )
import ToneMap.Cli.UI.Worker ( forkUiWorker )
import ToneMap.Core.Output ( OutputAssignmentL, OutputAssignmentF(..) )
import Control.Monad.Free ( foldFree )

interpretOutputAssignmentL :: Runtime -> OutputAssignmentL a -> IO a
interpretOutputAssignmentL runtime = foldFree (interpretOutputAssignmentF runtime)

interpretOutputAssignmentF :: Runtime -> OutputAssignmentF a -> IO a
interpretOutputAssignmentF runtime (AssignOutput _handle next) = do
  let Runtime { rtEventChan = eventChan } = runtime
  forkUiWorker eventChan
  pure (next ())
