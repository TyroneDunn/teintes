{-# LANGUAGE GADTs #-}
module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error, RenderRequestData(..) )
import ToneMap.Core.Input.Language.Event ( InputL )
import ToneMap.Core.Output.Language.Event ( OutputL )
import ToneMap.Core.Colours.Language.Event
  ( ColoursStoreL, ColoursStoreConfigurationL, ColoursStoreApiL, ColoursStoreEventL )
import ToneMap.Core.Mixtures.Language.Event
  ( MixturesStoreL, MixturesStoreConfigurationL, MixturesStoreApiL, MixturesStoreEventL )
import ToneMap.Core.Pigments.Language.Event ( PigmentsStoreL )
import Control.Monad.Free ( Free(..) )

type EventL = Free EventF

data EventF next
  = ErrorOccurred Error (() -> next)
  | RenderRequest RenderRequestData (() -> next)
  | TerminateAppRequest (() -> next)

  | forall a. ParseInput (InputL a) (a -> next)
  | forall a. ParseOutput (OutputL a) (a -> next)

  | forall a. ParseColoursStore (ColoursStoreL a) (a -> next)
  | forall a. ParseMixturesStore (MixturesStoreL a) (a -> next)
  | forall a. ParsePigmentsStore (PigmentsStoreL a) (a -> next)

instance Functor EventF where
  fmap g (ErrorOccurred err next)   = ErrorOccurred err (g . next)
  fmap g (RenderRequest rd next)    = RenderRequest rd (g . next)
  fmap g (TerminateAppRequest next) = TerminateAppRequest (g . next)

  fmap g (ParseInput script next) = ParseInput script (g . next)
  fmap g (ParseOutput script next) = ParseOutput script (g . next)
  fmap g (ParseColoursStore script next) = ParseColoursStore script (g . next)
  fmap g (ParseMixturesStore script next) = ParseMixturesStore script (g . next)
  fmap g (ParsePigmentsStore script next) = ParsePigmentsStore script (g . next)
