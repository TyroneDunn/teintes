{-# LANGUAGE GADTs #-}
module Teintes.Core.App.Language.Effect where

import Teintes.Core.App.Domain ( Error(..) )
import Teintes.Core.App.Domain.Render ( RenderRequestData )
import Teintes.Core.App.Language.Event ( EventL )
import Teintes.Core.Pigments.Language.Effect ( PigmentsStoreInitialisationL, PigmentsStoreControlL )
import Teintes.Core.Mixtures.Language.Effect ( MixturesStoreControlL )
import Teintes.Core.Colours.Language.Effect ( ColoursStoreControlL )
import Control.Monad.Free ( Free(..) )

type EffectL = Free EffectF

data EffectF next
  = DispatchEvent (EventL ()) (() -> next)
  | Render RenderRequestData (() -> next)
  | TerminateApp (() -> next)
  | ThrowError Error (() -> next)
  | forall a. EvalPigmentsStoreInitialisation (PigmentsStoreInitialisationL a) (a -> next)
  | forall a. EvalPigmentsStoreControl (PigmentsStoreControlL a) (a -> next)
  | forall a. EvalMixturesStoreControl (MixturesStoreControlL a) (a -> next)
  | forall a. EvalColoursStoreControl (ColoursStoreControlL a) (a -> next)

instance Functor EffectF where
  fmap g (DispatchEvent e next) = DispatchEvent e (g . next)
  fmap g (Render s next) = Render s (g . next)
  fmap g (TerminateApp next) = TerminateApp (g . next)
  fmap g (ThrowError e next) = ThrowError e (g . next)
  fmap g (EvalPigmentsStoreInitialisation script next) = EvalPigmentsStoreInitialisation script (g . next)
  fmap g (EvalPigmentsStoreControl script next) = EvalPigmentsStoreControl script (g . next)
  fmap g (EvalMixturesStoreControl script next) = EvalMixturesStoreControl script (g . next)
  fmap g (EvalColoursStoreControl script next) = EvalColoursStoreControl script (g . next)
