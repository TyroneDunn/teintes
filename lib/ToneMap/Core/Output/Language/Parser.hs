module ToneMap.Core.Output.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts ( assignOutput )
import ToneMap.Core.Output.Language.Event
  ( OutputDeclarationF(..)
  , OutputDeclarationL )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

parseOutputDeclarationL :: OutputDeclarationL a -> State (Model, EffectL ()) a
parseOutputDeclarationL script = foldFree parseOutputDeclarationF script

parseOutputDeclarationF :: OutputDeclarationF a -> State (Model, EffectL ()) a
parseOutputDeclarationF (DeclareOutput handle next) = do
  (model, effects) <- get
  put (model, effects >> assignOutput handle)
  return (next ())
