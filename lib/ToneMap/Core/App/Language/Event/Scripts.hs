module ToneMap.Core.App.Language.Event.Scripts where

import ToneMap.Core.App.Domain ( Error, ID, RenderRequestData(..) )
import ToneMap.Core.App.Language.Event ( EventL, EventF(..) )
import ToneMap.Core.Colours.Domain ( Colour )
import qualified ToneMap.Core.Colours.Language.Event as Colours
import ToneMap.Core.Mixtures.Domain ( Mixture )
import qualified ToneMap.Core.Mixtures.Language.Event as Mixtures
import ToneMap.Core.Pigments.Domain ( Pigment )
import qualified ToneMap.Core.Pigments.Language.Event as Pigments
import qualified ToneMap.Core.Input.Language.Event as Input
import ToneMap.Core.Output.Domain ( CharGrid, View(..) )
import qualified ToneMap.Core.Output.Language.Event as Output
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle, stdin, stdout )


-- Language
parseInputDecl :: Input.InputDeclarationL () -> EventL ()
parseInputDecl script = Free (ParseInputDeclaration script Pure)

parseInputApi :: Input.InputApiL () -> EventL ()
parseInputApi script = Free (ParseInputApiEvent script Pure)

parseInputEvent :: Input.InputEventL () -> EventL ()
parseInputEvent script = Free (ParseInputEvent script Pure)


parseOutputDecl :: Output.OutputDeclarationL () -> EventL ()
parseOutputDecl script = Free (ParseOutputDeclaration script Pure)


parseColoursStoreDecl :: Colours.ColoursStoreDeclarationL () -> EventL ()
parseColoursStoreDecl script = Free (ParseColoursStoreDeclaration script Pure)

parseColoursStoreApiEvent :: Colours.ColoursStoreApiL () -> EventL ()
parseColoursStoreApiEvent script = Free (ParseColoursStoreApiEvent script Pure)

parseColoursStoreEvent :: Colours.ColoursStoreEventL () -> EventL ()
parseColoursStoreEvent script = Free (ParseColoursStoreEvent script Pure)


parseMixturesStoreDecl :: Mixtures.MixturesStoreDeclarationL () -> EventL ()
parseMixturesStoreDecl script = Free (ParseMixturesStoreDeclaration script Pure)

parseMixturesStoreApiEvent :: Mixtures.MixturesStoreApiL () -> EventL ()
parseMixturesStoreApiEvent script = Free (ParseMixturesStoreApiEvent script Pure)

parseMixturesStoreEvent :: Mixtures.MixturesStoreEventL () -> EventL ()
parseMixturesStoreEvent script = Free (ParseMixturesStoreEvent script Pure)


parsePigmentsStoreDecl :: Pigments.PigmentsStoreDeclarationL () -> EventL ()
parsePigmentsStoreDecl script = Free (ParsePigmentsStoreDeclaration script Pure)

parsePigmentsStoreApiEvent :: Pigments.PigmentsStoreApiL () -> EventL ()
parsePigmentsStoreApiEvent script = Free (ParsePigmentsStoreApiEvent script Pure)

parsePigmentsStoreEvent :: Pigments.PigmentsStoreEventL () -> EventL ()
parsePigmentsStoreEvent script = Free (ParsePigmentsStoreEvent script Pure)


-- App Events
errorOccurred :: Error -> EventL ()
errorOccurred err = Free (ErrorOccurred err Pure)

requestRender :: RenderRequestData -> EventL ()
requestRender rd = Free (RenderRequest rd Pure)

requestTerminateApp :: EventL ()
requestTerminateApp = Free (TerminateAppRequest Pure)

initialiseCli :: EventL ()
initialiseCli = do
  declareFileStores
  declareStdIo

declareFileStores :: EventL ()
declareFileStores = do
  declareColoursFileStore  "data/colours.dat"
  declareMixturesFileStore "data/mixtures.dat"
  declarePigmentsFileStore "data/pigments.dat"

declareStdIo :: EventL ()
declareStdIo = do
  output stdout 500 300
  input stdin
  requestStartListening


-- Input Events
input :: Handle -> EventL ()
input handle = parseInputDecl (Input.input handle)

requestStartListening :: EventL ()
requestStartListening = parseInputApi Input.requestStartListening

requestStopListening :: EventL ()
requestStopListening = parseInputApi Input.requestStopListening

keyPressed :: Char -> EventL ()
keyPressed c = parseInputEvent (Input.keyPressed c)


-- Output Events
output :: Handle -> Int -> Int -> EventL ()
output handle w h = parseOutputDecl (Output.declareOutput handle w h)


-- Colours Events
declareColoursFileStore :: FilePath -> EventL ()
declareColoursFileStore fp = parseColoursStoreDecl (Colours.declareColoursFileStore fp)

requestLoadColours :: EventL ()
requestLoadColours = parseColoursStoreApiEvent Colours.requestLoadColours

requestLoadColour :: ID -> EventL ()
requestLoadColour mid = parseColoursStoreApiEvent (Colours.requestLoadColour mid)

requestStoreColour :: ID -> Colour -> EventL ()
requestStoreColour mid colour = parseColoursStoreApiEvent (Colours.requestStoreColour mid colour)


-- Mixtures Events
declareMixturesFileStore :: FilePath -> EventL ()
declareMixturesFileStore fp = parseMixturesStoreDecl (Mixtures.declareMixturesFileStore fp)

requestLoadMixtures :: EventL ()
requestLoadMixtures = parseMixturesStoreApiEvent Mixtures.requestLoadMixtures

requestLoadMixture :: ID -> EventL ()
requestLoadMixture mid = parseMixturesStoreApiEvent (Mixtures.requestLoadMixture mid)

requestStoreMixture :: ID -> Mixture -> EventL ()
requestStoreMixture mid mixture = parseMixturesStoreApiEvent (Mixtures.requestStoreMixture mid mixture)


-- Pigments Events
declarePigmentsFileStore :: FilePath -> EventL ()
declarePigmentsFileStore fp = parsePigmentsStoreDecl (Pigments.declarePigmentsFileStore fp)

requestLoadPigments :: EventL ()
requestLoadPigments = parsePigmentsStoreApiEvent Pigments.requestLoadPigments

requestLoadPigment :: ID -> EventL ()
requestLoadPigment pid = parsePigmentsStoreApiEvent (Pigments.requestLoadPigment pid)

requestStorePigment :: ID -> Pigment -> EventL ()
requestStorePigment pid p = parsePigmentsStoreApiEvent (Pigments.requestStorePigment pid p)
