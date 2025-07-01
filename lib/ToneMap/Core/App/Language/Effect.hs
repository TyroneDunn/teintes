{-# LANGUAGE GADTs, GeneralizedNewtypeDeriving #-}
module ToneMap.Core.App.Language.Effect where

import ToneMap.Core.App.Domain.Render
import ToneMap.Core.App.Domain
  ( Error(..)
  , ID
  , Result
  )
import ToneMap.Core.Pigments.Domain
  ( PigmentsMap
  , Pigment
  )
import ToneMap.Core.Pigments.Language.Effect
  ( PigmentsStoreEffect(..) )
import qualified ToneMap.Core.Pigments.Language.Effect as PE
import Control.Monad.Free ( Free(..) )

-- TODO - define granular Free eDSL with continuation logic and sequencing behaviours
-- data Effect
--   = AEf AppEffect
--  | PEf PigmentsEffect

data AppEffect next
  = ThrowError Error (() -> next)
  | Render RenderRequestData (() -> next)
  | forall a. EvalPigmentsStoreEffect (PigmentsStoreEffect a) (a -> next)
-- | EvalInputSourceEffect (InputSourceEffect a) (a -> next)

instance Functor AppEffect where
  fmap g (ThrowError e next) = ThrowError e (g . next)
  fmap g (Render s next) = Render s (g . next)
  fmap g (EvalPigmentsStoreEffect script next) = EvalPigmentsStoreEffect script (g . next)

newtype Effect a = Effect (Free AppEffect a)
  deriving (Functor, Applicative, Monad)


throwError :: Error -> Effect ()
throwError err
  = Effect (Free (ThrowError err Pure))

unhandledEvent :: Effect ()
unhandledEvent = throwError UnhandledEvent

render :: RenderRequestData -> Effect ()
render rd = Effect (Free (Render rd Pure))

renderPigment :: Pigment -> Effect ()
renderPigment p = Effect (Free (Render (RenderPigment p) Pure))



evalPigmentsStoreEffect :: PigmentsStoreEffect a -> Effect a
evalPigmentsStoreEffect script
  = Effect (Free (EvalPigmentsStoreEffect script Pure))


-- Pigments Store
loadPigments :: Effect (Result PigmentsMap)
loadPigments = evalPigmentsStoreEffect PE.loadPigments

loadPigment :: ID -> Effect (Result Pigment)
loadPigment pid = evalPigmentsStoreEffect (PE.loadPigment pid)

-- unhandledEvent :: Event -> Effect
-- unhandledEvent = AEf . UnhandledEvent

-- loadPigments :: Effect
-- loadPigments = PEf LoadPigments

-- loadPigment :: ID -> Effect
-- loadPigment = PEf . LoadPigment
-- ...
