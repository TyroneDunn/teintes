module ToneMap.Cli.Interpreter where

import ToneMap.Core.App.Language.Effect ( EffectL, EffectF(..) )
import ToneMap.Core.App.Domain ( Error(..) )
import ToneMap.Cli.Runtime ( Runtime(..) )
import ToneMap.Cli.Input.Interpreter ( interpretInputAssignmentL, interpretInputControlL )
import ToneMap.Cli.UI.Interpreter ( interpretOutputAssignmentL )
import ToneMap.Cli.Colours.Interpreter ( interpretColoursStoreControlL )
import ToneMap.Cli.Mixtures.Interpreter ( interpretMixturesStoreControlL )
import ToneMap.Cli.Pigments.Interpreter ( interpretPigmentsStoreInitialisationL, interpretPigmentsStoreControlL )
import Control.Monad.Free ( foldFree )
import System.Exit ( exitSuccess )

interpretEffectL :: Runtime -> EffectL a -> IO a
interpretEffectL runtime = foldFree (interpretEffectF runtime)

interpretEffectF :: Runtime -> EffectF a -> IO a
interpretEffectF (Runtime _eventChan _) (DispatchEvent _event next) = do
    putStrLn "[DEBUG] - ToneMap.Cli.Interpreter - Dispatch Event"
    pure (next ())

interpretEffectF (Runtime _eventChan _) (Render _ next) = do
    putStrLn "[DEBUG] - ToneMap.Cli.Interpreter - Render"
    pure (next ())

-- TODO - Ensure refs are disposed of safely
interpretEffectF _ (TerminateApp _) = exitSuccess


interpretEffectF (Runtime _eventChan _) (ThrowError UnhandledEvent next) = do
    putStrLn "[DEBUG] - ToneMap.Cli.Interpreter - Error - Unhandled Event"
    pure (next ())

interpretEffectF (Runtime _eventChan _) (ThrowError err next) = do
    --putStrLn "[DEBUG] - ToneMap.Cli.Interpreter - Error"
    putStrLn (show err)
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
    
interpretEffectF runtime (EvalColoursStoreControl effect next) = do
    result <- interpretColoursStoreControlL runtime effect
    pure (next result)

interpretEffectF runtime (EvalMixturesStoreControl effect next) = do
    result <- interpretMixturesStoreControlL runtime effect
    pure (next result)

interpretEffectF runtime (EvalPigmentsStoreInitialisation effect next) = do
    result <- interpretPigmentsStoreInitialisationL runtime effect
    pure (next result)
    
interpretEffectF runtime (EvalPigmentsStoreControl effect next) = do
    result <- interpretPigmentsStoreControlL runtime effect
    pure (next result)
