{-# LANGUAGE GADTs #-}
module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error )
import ToneMap.Core.App.Domain.Render ( RenderRequestData(..) )
import ToneMap.Core.Input.Language.Event ( InputDeclarationL, InputApiL, InputEventL )
import ToneMap.Core.Output.Language.Event ( OutputDeclarationL )
import ToneMap.Core.Colours.Language.Event
  ( ColoursStoreDeclarationL, ColoursStoreApiL, ColoursStoreEventL )
import ToneMap.Core.Mixtures.Language.Event
  ( MixturesStoreDeclarationL, MixturesStoreApiL, MixturesStoreEventL )
import ToneMap.Core.Pigments.Language.Event
  ( PigmentsStoreDeclarationL, PigmentsStoreApiL, PigmentsStoreEventL )
import Control.Monad.Free ( Free(..) )

data EventF next
  = ErrorOccurred Error (() -> next)
  | RenderRequest RenderRequestData (() -> next)
  | TerminateAppRequest (() -> next)

  | forall a. ParseInputDeclaration (InputDeclarationL a) (a -> next)
  | forall a. ParseInputApiEvent (InputApiL a) (a -> next)
  | forall a. ParseInputEvent (InputEventL a) (a -> next)

  | forall a. ParseOutputDeclaration (OutputDeclarationL a) (a -> next)

  | forall a. ParseColoursStoreDeclaration (ColoursStoreDeclarationL a) (a -> next)
  | forall a. ParseColoursStoreApiEvent (ColoursStoreApiL a) (a -> next)
  | forall a. ParseColoursStoreEvent (ColoursStoreEventL a) (a -> next)

  | forall a. ParseMixturesStoreDeclaration (MixturesStoreDeclarationL a) (a -> next)
  | forall a. ParseMixturesStoreApiEvent (MixturesStoreApiL a) (a -> next)
  | forall a. ParseMixturesStoreEvent (MixturesStoreEventL a) (a -> next)

  | forall a. ParsePigmentsStoreDeclaration (PigmentsStoreDeclarationL a) (a -> next)
  | forall a. ParsePigmentsStoreApiEvent (PigmentsStoreApiL a) (a -> next)
  | forall a. ParsePigmentsStoreEvent (PigmentsStoreEventL a) (a -> next)


instance Functor EventF where
  fmap g (ErrorOccurred err next)             = ErrorOccurred err (g . next)
  fmap g (RenderRequest rd next)              = RenderRequest rd (g . next)
  fmap g (TerminateAppRequest next)           = TerminateAppRequest (g . next)

  fmap g (ParseInputDeclaration script next)  = ParseInputDeclaration script (g . next)
  fmap g (ParseInputApiEvent script next)     = ParseInputApiEvent script (g . next)
  fmap g (ParseInputEvent script next)        = ParseInputEvent script (g . next)

  fmap g (ParseOutputDeclaration script next) = ParseOutputDeclaration script (g . next)

  fmap g (ParseColoursStoreDeclaration script next)  = ParseColoursStoreDeclaration  script (g . next)
  fmap g (ParseColoursStoreApiEvent script next)     = ParseColoursStoreApiEvent script (g . next)
  fmap g (ParseColoursStoreEvent script next)        = ParseColoursStoreEvent script (g . next)

  fmap g (ParseMixturesStoreDeclaration script next) = ParseMixturesStoreDeclaration script (g . next)
  fmap g (ParseMixturesStoreApiEvent script next)    = ParseMixturesStoreApiEvent script (g . next)
  fmap g (ParseMixturesStoreEvent script next)       = ParseMixturesStoreEvent script (g . next)

  fmap g (ParsePigmentsStoreDeclaration script next) = ParsePigmentsStoreDeclaration script (g . next)
  fmap g (ParsePigmentsStoreApiEvent script next)    = ParsePigmentsStoreApiEvent script (g . next)
  fmap g (ParsePigmentsStoreEvent script next)       = ParsePigmentsStoreEvent script (g . next)
  
type EventL = Free EventF
