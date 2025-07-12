module ToneMap.Core.Mixtures.Language.Parser where

import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.Mixtures.Language.Event ( MixturesStoreDeclarationL, MixturesStoreDeclarationF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State )

parseMixturesStoreDeclarationL :: MixturesStoreDeclarationL a -> State (Model, EffectL ()) a
parseMixturesStoreDeclarationL = foldFree parseMixturesStoreDeclarationF

parseMixturesStoreDeclarationF :: MixturesStoreDeclarationF a -> State (Model, EffectL ()) a
parseMixturesStoreDeclarationF (DeclareStore schema next) = do
  return (next ())
  

parseMixturesStoreApiL = undefined
parseMixturesStoreEventL = undefined
