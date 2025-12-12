{-# LANGUAGE GADTs #-}
module Teintes.InternalDSL.App.Event where

import Teintes.Core.App.Domain ( Error )
import Teintes.InternalDSL.Colours.Event
import Teintes.InternalDSL.Mixtures.Event
import Teintes.InternalDSL.Pigments.Event
import Control.Monad.Free

type EventL = Free EventF

data EventF next
  = forall a. ParseColoursStore (ColoursStoreL a) (a -> next)
  | forall a. ParseMixturesStore (MixturesStoreL a) (a -> next)
  | forall a. ParsePigmentsStore (PigmentsStoreL a) (a -> next)

instance Functor EventF where
  fmap g (ParseColoursStore script next) = ParseColoursStore script (g . next)
  fmap g (ParseMixturesStore script next) = ParseMixturesStore script (g . next)
  fmap g (ParsePigmentsStore script next) = ParsePigmentsStore script (g . next)
