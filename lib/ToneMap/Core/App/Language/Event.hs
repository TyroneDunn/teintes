{-# LANGUAGE GADTs #-}
module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error, ID )
import ToneMap.Core.App.Domain.Render ( RenderRequestData(..) )
--import ToneMap.Core.Colours.Event
--  ( ColoursStoreDeclarationL, ColoursStoreApiL, ColoursStoreEventL )
--import ToneMap.Core.Mixtures.Language
--  ( MixturesStoreDeclarationL, MixturesStoreApiL, MixturesStoreEventL )
import ToneMap.Core.Pigments.Domain ( Pigment )
import ToneMap.Core.Pigments.Language.Event
  ( PigmentsStoreDeclarationL, PigmentsStoreApiL, PigmentsStoreEventL )
import ToneMap.Core.Input.Language.Event
  ( InputDeclarationL, InputApiL, InputEventL )
import ToneMap.Core.Output.Language.Event ( OutputDeclarationL )
--import qualified ToneMap.Core.Colours.Language.Event as Colours
--import qualified ToneMap.Core.Mixtures.Language.Event as Mixtures
import qualified ToneMap.Core.Pigments.Language.Event as Pigments
import qualified ToneMap.Core.Input.Language.Event as Input
import qualified ToneMap.Core.Output.Language.Event as Output

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data EventF next
  = ErrorOccurred Error (() -> next)
  | RenderRequest RenderRequestData (() -> next)
  | TerminateAppRequest (() -> next)
  | forall a. ParseInputDeclaration  (InputDeclarationL a) (a -> next)
  | forall a. ParseInputApiEvent     (InputApiL a) (a -> next)
  | forall a. ParseInputEvent        (InputEventL a) (a -> next)
  | forall a. ParseOutputDeclaration (OutputDeclarationL a) (a -> next)
--  | forall a. ParseColoursStoreDeclaration  (ColoursStoreDeclaration a) (a -> next)
--  | forall a. ParseColoursStoreApiEvent  (ColoursStoreApiEvent a) (a -> next)
--  | forall a. ParseMixturesStoreDeclaration (MixturesStoreDeclaration a) (a -> next)
--  | forall a. ParseMixturesStoreEvent (MixturesStoreApiEvent a) (a -> next)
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
--  fmap g (ParseColoursEvent  script next) = ParseColoursEvent  script (g . next)
--  fmap g (ParseMixturesEvent script next) = ParseMixturesEvent script (g . next)
  fmap g (ParsePigmentsStoreDeclaration script next) = ParsePigmentsStoreDeclaration script (g . next)
  fmap g (ParsePigmentsStoreApiEvent script next) = ParsePigmentsStoreApiEvent script (g . next)
  fmap g (ParsePigmentsStoreEvent script next) = ParsePigmentsStoreEvent script (g . next)
  
type EventL = Free EventF


-- Scripts
parseInputDecl :: InputDeclarationL () -> EventL ()
parseInputDecl script = Free (ParseInputDeclaration script Pure)

parseInputApi :: InputApiL () -> EventL ()
parseInputApi script = Free (ParseInputApiEvent script Pure)

parseInputEvent :: InputEventL () -> EventL ()
parseInputEvent script = Free (ParseInputEvent script Pure)

parseOutputDecl :: OutputDeclarationL () -> EventL ()
parseOutputDecl script = Free (ParseOutputDeclaration script Pure)

parsePigmentsStoreDecl :: PigmentsStoreDeclarationL () -> EventL ()
parsePigmentsStoreDecl script = Free (ParsePigmentsStoreDeclaration script Pure)

parsePigmentsStoreApiEvent :: PigmentsStoreApiL () -> EventL ()
parsePigmentsStoreApiEvent script = Free (ParsePigmentsStoreApiEvent script Pure)

parsePigmentsStoreEvent :: PigmentsStoreEventL () -> EventL ()
parsePigmentsStoreEvent script = Free (ParsePigmentsStoreEvent script Pure)



-- App Events
errorOccurred :: Error -> EventL ()
errorOccurred err = Free (ErrorOccurred err Pure)

requestRender :: RenderRequestData -> EventL ()
requestRender rd = Free (RenderRequest rd Pure)

requestTerminateApp :: EventL ()
requestTerminateApp = Free (TerminateAppRequest Pure)


-- Input Events
input :: Handle -> EventL ()
input handle = parseInputDecl (Input.input handle)

requestStartListening :: EventL ()
requestStartListening = parseInputApi Input.startListeningRequest

requestStopListening :: EventL ()
requestStopListening = parseInputApi Input.stopListeningRequest

keyPressed :: Char -> EventL ()
keyPressed c = parseInputEvent (Input.keyPressed c)


-- Output Events
output :: Handle -> EventL ()
output handle = parseOutputDecl (Output.declareOutput handle)


-- Pigments Events
declarePigmentsFileStore :: FilePath -> EventL ()
declarePigmentsFileStore fp = parsePigmentsStoreDecl (Pigments.declarePigmentsFileStore fp)

requestLoadPigments :: EventL ()
requestLoadPigments = parsePigmentsStoreApiEvent Pigments.requestLoadPigments

requestLoadPigment :: ID -> EventL ()
requestLoadPigment pid = parsePigmentsStoreApiEvent (Pigments.requestLoadPigment pid)

requestStorePigment :: ID -> Pigment -> EventL ()
requestStorePigment pid p = parsePigmentsStoreApiEvent (Pigments.requestStorePigment pid p)
