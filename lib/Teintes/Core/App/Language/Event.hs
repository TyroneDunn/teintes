{-# LANGUAGE GADTs #-}
module Teintes.Core.App.Language.Event where

import Teintes.Core.App.Domain ( Error )
import Teintes.Core.Colours.Language.Event
import Teintes.Core.Mixtures.Language.Event
import Teintes.Core.Pigments.Language.Event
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
