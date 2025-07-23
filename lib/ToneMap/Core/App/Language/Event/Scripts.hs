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


parseColoursStore :: Colours.ColoursStoreL () -> EventL ()
parseColoursStore script = Free (ParseColoursStore script Pure)

parseColoursStoreConfig :: Colours.ColoursStoreConfigurationL () -> EventL ()
parseColoursStoreConfig = parseColoursStore . Colours.parseColoursStoreConfiguration

parseColoursStoreApi :: Colours.ColoursStoreApiL () -> EventL ()
parseColoursStoreApi = parseColoursStore . Colours.parseColoursStoreApi

parseColoursStoreEvent :: Colours.ColoursStoreEventL () -> EventL ()
parseColoursStoreEvent = parseColoursStore . Colours.parseColoursStoreEvent


parseMixturesStore :: Mixtures.MixturesStoreL () -> EventL ()
parseMixturesStore script = Free (ParseMixturesStore script Pure)

parseMixturesStoreConfig :: Mixtures.MixturesStoreConfigurationL () -> EventL ()
parseMixturesStoreConfig script = parseMixturesStore (Mixtures.parseMixturesStoreConfiguration script)

parseMixturesStoreApi :: Mixtures.MixturesStoreApiL () -> EventL ()
parseMixturesStoreApi script = parseMixturesStore (Mixtures.parseMixturesStoreApi script)

{-
parseMixturesStoreEvent :: Mixtures.MixturesStoreEventL () -> EventL ()
parseMixturesStoreEvent script = Free (Mixtures.ParseMixturesStoreEvent script Pure)
-}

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
  configFileStores
  configureStdIo

-- TODO - Improve naming, replace declare with config
configFileStores :: EventL ()
configFileStores = do
  configColoursFileStore "data/colours.dat"
  configMixturesFileStore "data/mixtures.dat"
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
configColoursFileStore :: FilePath -> EventL ()
configColoursFileStore fp = parseColoursStoreConfig (Colours.configColoursFileStore fp)

requestLoadColours :: EventL ()
requestLoadColours = parseColoursStoreApi Colours.requestLoadColours

requestLoadColour :: ID -> EventL ()
requestLoadColour mid = parseColoursStoreApi (Colours.requestLoadColour mid)

requestStoreColour :: ID -> Colour -> EventL ()
requestStoreColour mid colour = parseColoursStoreApi (Colours.requestStoreColour mid colour)


-- Mixtures Events
configMixturesFileStore :: FilePath -> EventL ()
configMixturesFileStore fp = parseMixturesStoreConfig (Mixtures.configMixturesFileStore fp)

requestLoadMixtures :: EventL ()
requestLoadMixtures = parseMixturesStoreApi Mixtures.requestLoadMixtures

requestLoadMixture :: ID -> EventL ()
requestLoadMixture mid = parseMixturesStoreApi (Mixtures.requestLoadMixture mid)

requestStoreMixture :: ID -> Mixture -> EventL ()
requestStoreMixture mid mixture = parseMixturesStoreApi (Mixtures.requestStoreMixture mid mixture)


-- Pigments Events
configPigmentsFileStore :: FilePath -> EventL ()
configPigmentsFileStore fp = parsePigmentsStoreConfig (Pigments.configPigmentsFileStore fp)

requestLoadPigments :: EventL ()
requestLoadPigments = parsePigmentsStoreApiEvent Pigments.requestLoadPigments

requestLoadPigment :: ID -> EventL ()
requestLoadPigment pid = parsePigmentsStoreApiEvent (Pigments.requestLoadPigment pid)

requestStorePigment :: ID -> Pigment -> EventL ()
requestStorePigment pid p = parsePigmentsStoreApiEvent (Pigments.requestStorePigment pid p)
