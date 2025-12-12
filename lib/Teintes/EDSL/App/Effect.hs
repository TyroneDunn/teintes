{-# LANGUAGE GADTs #-}
module Teintes.EDSL.App.Effect where

import Teintes.Core.App.Domain ( Error(..) )
import Teintes.EDSL.App.Event
import Teintes.EDSL.Pigments.Effect
import Teintes.EDSL.Mixtures.Effect
import Teintes.EDSL.Colours.Effect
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
