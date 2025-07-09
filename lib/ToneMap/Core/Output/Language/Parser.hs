module ToneMap.Core.Output.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts ( assignOutput )
import ToneMap.Core.Output.Language.Event
  ( OutputDeclarationF(..)
  , OutputDeclarationL     )
import Control.Monad.Free ( Free (..) )

parseOutputDeclaration :: Model -> EffectL a -> OutputDeclarationL () -> (Model, EffectL ())
parseOutputDeclaration model effects (Free (DeclareOutput handle _))
  = (model, effects >> assignOutput handle)
