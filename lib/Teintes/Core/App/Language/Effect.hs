{-# LANGUAGE GADTs #-}
module Teintes.Core.App.Language.Effect where

import Teintes.Core.App.Domain ( Error(..) )
import Teintes.Core.App.Language.Event
import Teintes.Core.Pigments.Language.Effect
import Teintes.Core.Mixtures.Language.Effect
import Teintes.Core.Colours.Language.Effect
import Control.Monad.Free

type EffectL = Free EffectF

data EffectF next
  = ThrowError Error (() -> next)
  | forall a. EvalColoursStoreControl (ColoursStoreControlL a) (a -> next)
  | forall a. EvalMixturesStoreControl (MixturesStoreControlL a) (a -> next)
  | forall a. EvalPigmentsStoreControl (PigmentsStoreControlL a) (a -> next)

instance Functor EffectF where
  fmap g (ThrowError e next) = ThrowError e (g . next)
  fmap g (EvalColoursStoreControl script next) = EvalColoursStoreControl script (g . next)
  fmap g (EvalMixturesStoreControl script next) = EvalMixturesStoreControl script (g . next)
  fmap g (EvalPigmentsStoreControl script next) = EvalPigmentsStoreControl script (g . next)
