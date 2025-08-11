{-# LANGUAGE GADTs #-}
module ToneMap.Core.App.Language.Effect where

import ToneMap.Core.App.Domain ( Error(..) )
import ToneMap.Core.App.Domain.Render ( RenderRequestData )
import ToneMap.Core.App.Language.Event ( EventL )
import ToneMap.Core.Input.Language.Effect ( InputAssignmentL, InputControlL )
import ToneMap.Core.Output.Language.Effect ( OutputAssignmentL )
import ToneMap.Core.Pigments.Language.Effect ( PigmentsStoreInitialisationL, PigmentsStoreControlL )
import ToneMap.Core.Mixtures.Language.Effect ( MixturesStoreControlL )
import ToneMap.Core.Colours.Language.Effect ( ColoursStoreControlL )
import Control.Monad.Free ( Free(..) )

type EffectL = Free EffectF

data EffectF next
  = DispatchEvent (EventL ()) (() -> next)
  | Render RenderRequestData (() -> next)
  | TerminateApp (() -> next)
  | ThrowError Error (() -> next)
  | forall a. EvalInputAssignment (InputAssignmentL a) (a -> next)
  | forall a. EvalInputControl (InputControlL a) (a -> next)
  | forall a. EvalOutputAssignment (OutputAssignmentL a) (a -> next)
  | forall a. EvalPigmentsStoreInitialisation (PigmentsStoreInitialisationL a) (a -> next)
  | forall a. EvalPigmentsStoreControl (PigmentsStoreControlL a) (a -> next)
  | forall a. EvalMixturesStoreControl (MixturesStoreControlL a) (a -> next)
  | forall a. EvalColoursStoreControl (ColoursStoreControlL a) (a -> next)

instance Functor EffectF where
  fmap g (DispatchEvent e next) = DispatchEvent e (g . next)
  fmap g (Render s next) = Render s (g . next)
  fmap g (TerminateApp next) = TerminateApp (g . next)
  fmap g (ThrowError e next) = ThrowError e (g . next)
  fmap g (EvalInputAssignment script next) = EvalInputAssignment script (g . next)
  fmap g (EvalInputControl script next) = EvalInputControl script (g . next)
  fmap g (EvalOutputAssignment script next) = EvalOutputAssignment script (g . next)
  fmap g (EvalPigmentsStoreInitialisation script next) = EvalPigmentsStoreInitialisation script (g . next)
  fmap g (EvalPigmentsStoreControl script next) = EvalPigmentsStoreControl script (g . next)
  fmap g (EvalMixturesStoreControl script next) = EvalMixturesStoreControl script (g . next)
  fmap g (EvalColoursStoreControl script next) = EvalColoursStoreControl script (g . next)
