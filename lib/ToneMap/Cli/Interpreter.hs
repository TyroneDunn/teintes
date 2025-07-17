module ToneMap.Cli.Interpreter where

import ToneMap.Core.App.Language.Effect ( EffectL, EffectF(..) )
import ToneMap.Core.App.Domain ( Error(..), RenderRequestData(..) )
import ToneMap.Cli.Runtime ( Runtime(..) )
import ToneMap.Cli.Input.Interpreter ( interpretInputAssignmentL, interpretInputControlL )
import ToneMap.Cli.Output.Interpreter ( interpretOutputAssignmentL, interpretOutputControlL )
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

interpretEffectF (Runtime _eventChan _) (Render (RenderModel _model) next) = do
    putStrLn "[DEBUG] - ToneMap.Cli.Interpreter - Render Model"
    pure (next ())

interpretEffectF (Runtime _eventChan _) (Render (RenderView _view) next) = do
    -- TODO - Dispatch event to output worker and interpreter
    putStrLn "[DEBUG] - ToneMap.Cli.Interpreter - Render View"
    pure (next ())

interpretEffectF (Runtime _eventChan _) (TerminateApp next) = do
    putStrLn "[DEBUG] - ToneMap.Cli.Interpreter - Terminate App"
    _ <- exitSuccess
    pure (next ())

interpretEffectF (Runtime _eventChan _) (ThrowError UnhandledEvent next) = do
    putStrLn "[DEBUG] - ToneMap.Cli.Interpreter - Error - Unhandled Event"
    pure (next ())

interpretEffectF (Runtime _eventChan _) (ThrowError _err next) = do
    putStrLn "[DEBUG] - ToneMap.Cli.Interpreter - Error"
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
