{-# LANGUAGE GADTs #-}
module Teintes.Core.App.Language.Event where

import Teintes.Core.App.Domain ( Error )
import Teintes.Core.Colours.Language.Event ( ColoursStoreL )
import Teintes.Core.Mixtures.Language.Event ( MixturesStoreL )
import Teintes.Core.Pigments.Language.Event ( PigmentsStoreL )
import Control.Monad.Free ( Free(..) )

type EventL = Free EventF

data EventF next
  = ErrorOccurred Error (() -> next)  -- TODO - Improve naming
  | TerminateAppRequest (() -> next)
  | forall a. ParseColoursStore (ColoursStoreL a) (a -> next)
  | forall a. ParseMixturesStore (MixturesStoreL a) (a -> next)
  | forall a. ParsePigmentsStore (PigmentsStoreL a) (a -> next)

instance Functor EventF where
  fmap g (ErrorOccurred err next) = ErrorOccurred err (g . next)
  fmap g (TerminateAppRequest next) = TerminateAppRequest (g . next)
  fmap g (ParseColoursStore script next) = ParseColoursStore script (g . next)
  fmap g (ParseMixturesStore script next) = ParseMixturesStore script (g . next)
  fmap g (ParsePigmentsStore script next) = ParsePigmentsStore script (g . next)
