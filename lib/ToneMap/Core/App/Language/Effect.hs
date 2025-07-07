{-# LANGUAGE GADTs, GeneralizedNewtypeDeriving #-}
module ToneMap.Core.App.Language.Effect where

import ToneMap.Core.App.Domain.Render
import ToneMap.Core.App.Domain
  ( Error(..), ID, Result )

import ToneMap.Core.App.Language.Event
import ToneMap.Core.Pigments.Domain
  ( PigmentsMap , Pigment )
import ToneMap.Core.Pigments.Language.Effect
  ( PigmentsStoreEffect(..) )
import qualified ToneMap.Core.Pigments.Language.Effect as PE
import ToneMap.Core.Input.Language.Effect
import ToneMap.Core.Output.Language.Effect
import Control.Monad.Free ( Free(..) )


data EffectF next
  = DispatchEvent (EventL ()) (() -> next)
  | DoNothing (() -> next)
  | ThrowError Error (() -> next)
  | Render RenderRequestData (() -> next)
  | TerminateApp (() -> next)
  | forall a. EvalPigmentsStoreEffect (PigmentsStoreEffect a) (a -> next)
  | forall a. EvalInputAssignment (InputAssignmentL a) (a -> next)
  | forall a. EvalInputControl (InputControlL a) (a -> next)
  | forall a. EvalOutputDefinition (OutputDefinitionL a) (a -> next)
  | forall a. EvalOutputControl (OutputControlL a) (a -> next)

instance Functor EffectF where
  fmap g (DispatchEvent e next) = DispatchEvent e (g . next)
  fmap g (DoNothing next) = DoNothing (g . next)
  fmap g (ThrowError e next) = ThrowError e (g . next)
  fmap g (Render s next) = Render s (g . next)
  fmap g (TerminateApp next) = TerminateApp (g . next)
  fmap g (EvalPigmentsStoreEffect script next) = EvalPigmentsStoreEffect script (g . next)
  fmap g (EvalInputAssignment script next) = EvalInputAssignment script (g . next)
  fmap g (EvalInputControl script next) = EvalInputControl script (g . next)
  fmap g (EvalOutputDefinition script next) = EvalOutputDefinition script (g . next)
  fmap g (EvalOutputControl script next) = EvalOutputControl script (g . next)
  
newtype EffectL a = EffectL (Free EffectF a)
  deriving (Functor, Applicative, Monad)


-- App Effects
dispatchEvent :: EventL () -> EffectL ()
dispatchEvent event = EffectL (Free (DispatchEvent event Pure))

doNothing :: EffectL ()
doNothing = EffectL (Free (DoNothing Pure))

invalidInput :: String -> EffectL ()
invalidInput msg = throwError (InvalidInput msg)

render :: RenderRequestData -> EffectL ()
render rd = EffectL (Free (Render rd Pure))

renderPigment :: Pigment -> EffectL ()
renderPigment p = EffectL (Free (Render (RenderPigment p) Pure))

terminateApp :: EffectL ()
terminateApp = EffectL (Free (TerminateApp Pure))

throwError :: Error -> EffectL ()
throwError err
  = EffectL (Free (ThrowError err Pure))

unhandledEvent :: EffectL ()
unhandledEvent = throwError UnhandledEvent


-- Input Effects
-- ...


-- Output Effects
-- ...



-- Pigments Store
evalPigmentsStoreEffect :: PigmentsStoreEffect a -> EffectL a
evalPigmentsStoreEffect script
  = EffectL (Free (EvalPigmentsStoreEffect script Pure))

loadPigments :: EffectL (Result PigmentsMap)
loadPigments = evalPigmentsStoreEffect PE.loadPigments

loadPigment :: ID -> EffectL (Result Pigment)
loadPigment pid = evalPigmentsStoreEffect (PE.loadPigment pid)

-- unhandledEvent :: Event -> Effect
-- unhandledEvent = AEf . UnhandledEvent

-- loadPigments :: Effect
-- loadPigments = PEf LoadPigments

-- loadPigment :: ID -> Effect
-- loadPigment = PEf . LoadPigment
-- ...
