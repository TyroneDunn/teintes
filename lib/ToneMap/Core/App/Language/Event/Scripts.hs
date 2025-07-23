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


-- Language Domains
parseInput :: Input.InputL () -> EventL ()
parseInput script = Free (ParseInput script Pure)

parseInputConfig :: Input.InputConfigurationL () -> EventL ()
parseInputConfig script = parseInput (Input.parseInputConfiguration script)

parseInputApi :: Input.InputApiL () -> EventL ()
parseInputApi script = parseInput (Input.parseInputApiEvent script)

parseInputEvent :: Input.InputEventL () -> EventL ()
parseInputEvent script = parseInput (Input.parseInputEvent script)


parseOutput :: Output.OutputL () -> EventL ()
parseOutput script = Free (ParseOutput script Pure)

parseOutputConfig :: Output.OutputConfigurationL () -> EventL ()
parseOutputConfig script = parseOutput (Output.parseOutputConfiguration script)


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


parsePigmentsStore :: Pigments.PigmentsStoreL () -> EventL ()
parsePigmentsStore script = Free (ParsePigmentsStore script Pure)

parsePigmentsStoreConfig :: Pigments.PigmentsStoreConfigurationL () -> EventL ()
parsePigmentsStoreConfig script = parsePigmentsStore (Pigments.parsePigmentsStoreConfiguration script)

parsePigmentsStoreApiEvent :: Pigments.PigmentsStoreApiL () -> EventL ()
parsePigmentsStoreApiEvent script = parsePigmentsStore (Pigments.parsePigmentsStoreApi script)

parsePigmentsStoreEvent :: Pigments.PigmentsStoreEventL () -> EventL ()
parsePigmentsStoreEvent script = parsePigmentsStore (Pigments.parsePigmentsStoreEvent script)


-- App Events
errorOccurred :: Error -> EventL ()
errorOccurred err = Free (ErrorOccurred err Pure)

requestRender :: RenderRequestData -> EventL ()
requestRender rd = Free (RenderRequest rd Pure)

requestTerminateApp :: EventL ()
requestTerminateApp = Free (TerminateAppRequest Pure)

configureStdCli :: EventL ()
configureStdCli = do
  declareFileStores
  configureStdIo

-- TODO - Improve naming, replace declare with config
declareFileStores :: EventL ()
declareFileStores = do
  declareColoursFileStore  "data/colours.dat"
  declareMixturesFileStore "data/mixtures.dat"
  configPigmentsFileStore "data/pigments.dat"

configureStdIo :: EventL ()
configureStdIo = do
  configureOutput stdout 500 300
  configureInput stdin
  requestStartListening


-- Input Events
configureInput :: Handle -> EventL ()
configureInput handle = parseInputConfig (Input.configInput handle)

requestStartListening :: EventL ()
requestStartListening = parseInputApi Input.requestStartListening

requestStopListening :: EventL ()
requestStopListening = parseInputApi Input.requestStopListening

keyPressed :: Char -> EventL ()
keyPressed c = parseInputEvent (Input.keyPressed c)


-- Output Events
configureOutput :: Handle -> Int -> Int -> EventL ()
configureOutput handle w h = parseOutputConfig (Output.configureOutput handle w h)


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
configPigmentsFileStore :: FilePath -> EventL ()
configPigmentsFileStore fp = parsePigmentsStoreConfig (Pigments.configPigmentsFileStore fp)

requestLoadPigments :: EventL ()
requestLoadPigments = parsePigmentsStoreApiEvent Pigments.requestLoadPigments

requestLoadPigment :: ID -> EventL ()
requestLoadPigment pid = parsePigmentsStoreApiEvent (Pigments.requestLoadPigment pid)

requestStorePigment :: ID -> Pigment -> EventL ()
requestStorePigment pid p = parsePigmentsStoreApiEvent (Pigments.requestStorePigment pid p)
