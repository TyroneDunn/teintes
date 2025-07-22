{-# LANGUAGE GADTs #-}
module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error, RenderRequestData(..) )
import ToneMap.Core.Input.Language.Event ( InputL )
import ToneMap.Core.Output.Language.Event ( OutputConfigurationL )
import ToneMap.Core.Colours.Language.Event
  ( ColoursStoreDeclarationL, ColoursStoreApiL, ColoursStoreEventL )
import ToneMap.Core.Mixtures.Language.Event
  ( MixturesStoreDeclarationL, MixturesStoreApiL, MixturesStoreEventL )
import ToneMap.Core.Pigments.Language.Event
  ( PigmentsStoreL, PigmentsStoreConfigurationL, PigmentsStoreApiL, PigmentsStoreEventL )
import Control.Monad.Free ( Free(..) )

type EventL = Free EventF

data EventF next
  = ErrorOccurred Error (() -> next)
  | RenderRequest RenderRequestData (() -> next)
  | TerminateAppRequest (() -> next)

  | forall a. ParseInput (InputL a) (a -> next)

  | forall a. ParseOutputConfiguration (OutputConfigurationL a) (a -> next)

  | forall a. ParseColoursStoreDeclaration (ColoursStoreDeclarationL a) (a -> next)
  | forall a. ParseColoursStoreApiEvent (ColoursStoreApiL a) (a -> next)
  | forall a. ParseColoursStoreEvent (ColoursStoreEventL a) (a -> next)

  | forall a. ParseMixturesStoreDeclaration (MixturesStoreDeclarationL a) (a -> next)
  | forall a. ParseMixturesStoreApiEvent (MixturesStoreApiL a) (a -> next)
  | forall a. ParseMixturesStoreEvent (MixturesStoreEventL a) (a -> next)

  | forall a. ParsePigmentsStore (PigmentsStoreL a) (a -> next)
  | forall a. ParsePigmentsStoreConfiguration (PigmentsStoreConfigurationL a) (a -> next)
  | forall a. ParsePigmentsStoreApiEvent (PigmentsStoreApiL a) (a -> next)
  | forall a. ParsePigmentsStoreEvent (PigmentsStoreEventL a) (a -> next)

instance Functor EventF where
  fmap g (ErrorOccurred err next)   = ErrorOccurred err (g . next)
  fmap g (RenderRequest rd next)    = RenderRequest rd (g . next)
  fmap g (TerminateAppRequest next) = TerminateAppRequest (g . next)

  fmap g (ParseInput script next) = ParseInput script (g . next)

  fmap g (ParseOutputConfiguration script next) = ParseOutputConfiguration script (g . next)

  fmap g (ParseColoursStoreDeclaration script next)  = ParseColoursStoreDeclaration  script (g . next)
  fmap g (ParseColoursStoreApiEvent script next)     = ParseColoursStoreApiEvent script (g . next)
  fmap g (ParseColoursStoreEvent script next)        = ParseColoursStoreEvent script (g . next)

  fmap g (ParseMixturesStoreDeclaration script next) = ParseMixturesStoreDeclaration script (g . next)
  fmap g (ParseMixturesStoreApiEvent script next)    = ParseMixturesStoreApiEvent script (g . next)
  fmap g (ParseMixturesStoreEvent script next)       = ParseMixturesStoreEvent script (g . next)

  fmap g (ParsePigmentsStore script next) = ParsePigmentsStore script (g . next)
  fmap g (ParsePigmentsStoreConfiguration script next) = ParsePigmentsStoreConfiguration script (g . next)
  fmap g (ParsePigmentsStoreApiEvent script next)    = ParsePigmentsStoreApiEvent script (g . next)
  fmap g (ParsePigmentsStoreEvent script next)       = ParsePigmentsStoreEvent script (g . next)
