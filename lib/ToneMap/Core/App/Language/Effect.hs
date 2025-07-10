{-# LANGUAGE GADTs, GeneralizedNewtypeDeriving #-}
module ToneMap.Core.App.Language.Effect where

import ToneMap.Core.App.Domain ( Error(..) )
import ToneMap.Core.App.Domain.Render ( RenderRequestData )
import ToneMap.Core.App.Language.Event ( EventL )
import ToneMap.Core.Input.Language.Effect
  ( InputAssignmentL, InputControlL )
import ToneMap.Core.Output.Language.Effect
  ( OutputAssignmentL, OutputControlL )
import ToneMap.Core.Pigments.Language.Effect
  ( PigmentsStoreInitialisationL, PigmentsStoreControlL )
import Control.Monad.Free ( Free(..) )

data EffectF next
  = DispatchEvent (EventL ()) (() -> next)
  | Empty (() -> next)
  | ThrowError Error (() -> next)
  | Render RenderRequestData (() -> next)
  | TerminateApp (() -> next)
  | forall a. EvalInputAssignment (InputAssignmentL a) (a -> next)
  | forall a. EvalInputControl (InputControlL a) (a -> next)
  | forall a. EvalOutputAssignment (OutputAssignmentL a) (a -> next)
  | forall a. EvalOutputControl (OutputControlL a) (a -> next)
  | forall a. EvalPigmentsStoreInitialisation (PigmentsStoreInitialisationL a) (a -> next)
  | forall a. EvalPigmentsStoreControl (PigmentsStoreControlL a) (a -> next)

instance Functor EffectF where
  fmap g (DispatchEvent e next) = DispatchEvent e (g . next)
  fmap g (Empty next) = Empty (g . next)
  fmap g (ThrowError e next) = ThrowError e (g . next)
  fmap g (Render s next) = Render s (g . next)
  fmap g (TerminateApp next) = TerminateApp (g . next)
  fmap g (EvalPigmentsStoreControl script next) = EvalPigmentsStoreControl script (g . next)
  fmap g (EvalPigmentsStoreInitialisation script next) = EvalPigmentsStoreInitialisation script (g . next)
  fmap g (EvalInputAssignment script next) = EvalInputAssignment script (g . next)
  fmap g (EvalInputControl script next) = EvalInputControl script (g . next)
  fmap g (EvalOutputAssignment script next) = EvalOutputAssignment script (g . next)
  fmap g (EvalOutputControl script next) = EvalOutputControl script (g . next)
  
newtype EffectL a = EffectL (Free EffectF a)
  deriving (Functor, Applicative, Monad)
