{-# LANGUAGE GADTs, GeneralizedNewtypeDeriving #-}
module ToneMap.Core.App.Language.Effect where

import ToneMap.Core.App.Language.Event
import ToneMap.Core.Pigments.Domain (PigmentsMap, Pigment)
import ToneMap.Core.Pigments.Language.Effect (PigmentsStoreEffect(..))
import qualified ToneMap.Core.Pigments.Language.Effect as PE
import Common.ID (ID)
import Common.Result (AppError(..), Result)
import Control.Monad.Free (Free(..))

-- TODO - define granular Free eDSL with continuation logic and sequencing behaviours
-- data Effect
--   = AEf AppEffect
--  | PEf PigmentsEffect

data AppEffect next
  = ThrowError AppError (() -> next)
  | Render String (() -> next)
  | forall a. EvalPigmentsStoreEffect (PigmentsStoreEffect a) (a -> next)
--  = UnhandledEvent Event

instance Functor AppEffect where
  fmap g (ThrowError e next) = ThrowError e (g . next)
  fmap g (Render s next) = Render s (g . next)
  fmap g (EvalPigmentsStoreEffect script next) = EvalPigmentsStoreEffect script (g . next)

newtype AppEffectL a = AppEffectL (Free AppEffect a)
  deriving (Functor, Applicative, Monad)


throwError :: AppError -> AppEffectL ()
throwError err
  = AppEffectL (Free (ThrowError err Pure))

unhandledEvent :: AppEffectL ()
unhandledEvent = throwError UnhandledEvent

render :: String  -> AppEffectL ()
render s
  = AppEffectL (Free (Render s Pure))

evalPigmentsStoreEffect :: PigmentsStoreEffect a -> AppEffectL a
evalPigmentsStoreEffect script
  = AppEffectL (Free (EvalPigmentsStoreEffect script Pure))


-- Pigments Store
loadPigments :: AppEffectL (Result PigmentsMap)
loadPigments = evalPigmentsStoreEffect PE.loadPigments

loadPigment :: ID -> AppEffectL (Result Pigment)
loadPigment pid = evalPigmentsStoreEffect (PE.loadPigment pid)

-- unhandledEvent :: Event -> Effect
-- unhandledEvent = AEf . UnhandledEvent

-- loadPigments :: Effect
-- loadPigments = PEf LoadPigments

-- loadPigment :: ID -> Effect
-- loadPigment = PEf . LoadPigment
-- ...
