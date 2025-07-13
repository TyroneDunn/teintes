module ToneMap.Cli.Interpreter where

import ToneMap.Core.App.Language.Effect ( EffectL, EffectF(..) )
import ToneMap.Cli.Runtime ( Runtime(..) )
import ToneMap.Cli.Input.Interpreter ( interpretInputAssignmentL, interpretInputControlL )
import ToneMap.Cli.Output.Interpreter ( interpretOutputAssignmentL, interpretOutputControlL )
import ToneMap.Cli.Pigments.Interpreter
  ( interpretPigmentsStoreInitialisationL
  , interpretPigmentsStoreControlL )
import Control.Monad.Free ( foldFree )
import System.Exit ( exitSuccess )

interpretEffectL :: Runtime -> EffectL a -> IO a
interpretEffectL runtime = foldFree (interpretEffectF runtime)

interpretEffectF :: Runtime -> EffectF a -> IO a
interpretEffectF (Runtime _eventChan _) (DispatchEvent _event next) = do
    pure (next ())

interpretEffectF (Runtime _eventChan _) (Render _ next) = do
    pure (next ())

interpretEffectF (Runtime _eventChan _) (TerminateApp next) = do
    putStrLn "[DEBUG] - Cli.Interpreter - Terminate App"
    exitSuccess
    pure (next ())

interpretEffectF (Runtime _eventChan _) (ThrowError _err next) = do
    pure (next ())


interpretEffectF runtime (EvalInputAssignment effect next) = do
    result <- interpretInputAssignmentL runtime effect
    pure (next result)

interpretEffectF runtime (EvalInputControl effect next) = do
    result <- interpretInputControlL runtime effect
    pure (next result)


interpretEffectF runtime (EvalOutputAssignment effect next) = do
    result <- interpretOutputAssignmentL runtime effect
    pure (next result)

interpretEffectF runtime (EvalOutputControl effect next) = do
    result <- interpretOutputControlL runtime effect
    pure (next result)
    

interpretEffectF runtime (EvalPigmentsStoreInitialisation effect next) = do
    result <- interpretPigmentsStoreInitialisationL runtime effect
    pure (next result)
    
interpretEffectF runtime (EvalPigmentsStoreControl effect next) = do
    result <- interpretPigmentsStoreControlL runtime effect
    pure (next result)
