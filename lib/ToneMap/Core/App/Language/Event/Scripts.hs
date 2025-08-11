module ToneMap.Core.App.Language.Event.Scripts where

import ToneMap.Core.App.Domain ( Error, ID )
import ToneMap.Core.App.Language.Event ( EventL, EventF(..) )
import ToneMap.Core.Output.Domain ( View(..) ) 
import qualified ToneMap.Core.Input.Language.Event as Input
import qualified ToneMap.Core.Output.Language.Event as Output
import ToneMap.Core.Colours.Domain ( Colour )
import qualified ToneMap.Core.Colours.Language.Event as Colours
import ToneMap.Core.Mixtures.Domain ( Mixture, MixtureUnit )
import qualified ToneMap.Core.Mixtures.Language.Event as Mixtures
import ToneMap.Core.Pigments.Domain ( Pigment )
import qualified ToneMap.Core.Pigments.Language.Event as Pigments
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle, stdout )


-- Language Domains
parseInput :: Input.InputL () -> EventL ()
parseInput script = Free (ParseInput script Pure)

parseInputConfig :: Input.InputConfigurationL () -> EventL ()
parseInputConfig = parseInput . Input.parseInputConfiguration

parseInputApi :: Input.InputApiL () -> EventL ()
parseInputApi = parseInput . Input.parseInputApi

parseInputEvent :: Input.InputEventL () -> EventL ()
parseInputEvent = parseInput . Input.parseInputEvent


parseOutput :: Output.OutputL () -> EventL ()
parseOutput script = Free (ParseOutput script Pure)

parseOutputConfig :: Output.OutputConfigurationL () -> EventL ()
parseOutputConfig = parseOutput . Output.parseOutputConfiguration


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
parseMixturesStoreConfig = parseMixturesStore . Mixtures.parseMixturesStoreConfiguration

parseMixturesStoreApi :: Mixtures.MixturesStoreApiL () -> EventL ()
parseMixturesStoreApi = parseMixturesStore . Mixtures.parseMixturesStoreApi

{-
parseMixturesStoreEvent :: Mixtures.MixturesStoreEventL () -> EventL ()
parseMixturesStoreEvent script = Free (Mixtures.ParseMixturesStoreEvent script Pure)
-}

parsePigmentsStore :: Pigments.PigmentsStoreL () -> EventL ()
parsePigmentsStore script = Free (ParsePigmentsStore script Pure)

parsePigmentsStoreConfig :: Pigments.PigmentsStoreConfigurationL () -> EventL ()
parsePigmentsStoreConfig = parsePigmentsStore . Pigments.parsePigmentsStoreConfiguration

parsePigmentsStoreApiEvent :: Pigments.PigmentsStoreApiL () -> EventL ()
parsePigmentsStoreApiEvent = parsePigmentsStore . Pigments.parsePigmentsStoreApi

parsePigmentsStoreEvent :: Pigments.PigmentsStoreEventL () -> EventL ()
parsePigmentsStoreEvent = parsePigmentsStore . Pigments.parsePigmentsStoreEvent


-- App Events
errorOccurred :: Error -> EventL ()  -- TODO - Improve naming
errorOccurred err = Free (ErrorOccurred err Pure)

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
  configOutput stdout
  --configureInput stdin


-- Input Events
configureInput :: Handle -> EventL ()
configureInput = parseInputConfig . Input.configInput

requestStartListening :: EventL ()
requestStartListening = parseInputApi Input.requestStartListening

requestStopListening :: EventL ()
requestStopListening = parseInputApi Input.requestStopListening

keyPressed :: Char -> EventL ()
keyPressed = parseInputEvent . Input.keyPressed


-- Output Events
configOutput :: Handle -> EventL ()
configOutput = parseOutputConfig . Output.configOutput


-- Colours Events
configColoursFileStore :: FilePath -> EventL ()
configColoursFileStore = parseColoursStoreConfig . Colours.configColoursFileStore

requestShowColours :: EventL ()
requestShowColours = parseColoursStoreApi Colours.requestShowColours

requestShowColour :: ID -> EventL ()
requestShowColour = parseColoursStoreApi . Colours.requestShowColour

requestStoreColour :: ID -> Colour -> EventL ()
requestStoreColour mid colour = parseColoursStoreApi (Colours.requestStoreColour mid colour)

requestModifyColour :: ID -> Colour -> EventL ()
requestModifyColour mid colour = parseColoursStoreApi (Colours.requestModifyColour mid colour)

requestRemoveColour :: ID -> EventL ()
requestRemoveColour = parseColoursStoreApi . Colours.requestRemoveColour


-- Mixtures Events
configMixturesFileStore :: FilePath -> EventL ()
configMixturesFileStore = parseMixturesStoreConfig . Mixtures.configMixturesFileStore

requestShowMixtures :: EventL ()
requestShowMixtures = parseMixturesStoreApi Mixtures.requestShowMixtures

requestShowMixture :: ID -> EventL ()
requestShowMixture = parseMixturesStoreApi . Mixtures.requestShowMixture

requestStoreMixture :: ID -> Mixture -> EventL ()
requestStoreMixture mid mixture = parseMixturesStoreApi (Mixtures.requestStoreMixture mid mixture)

requestAppendMixtureUnit :: ID -> MixtureUnit -> EventL ()
requestAppendMixtureUnit mid mu = parseMixturesStoreApi (Mixtures.requestAppendMixtureUnit mid mu)

requestRemoveMixture :: ID -> EventL ()
requestRemoveMixture = parseMixturesStoreApi . Mixtures.requestRemoveMixture


-- Pigments Events
configPigmentsFileStore :: FilePath -> EventL ()
configPigmentsFileStore = parsePigmentsStoreConfig . Pigments.configPigmentsFileStore

requestShowPigments :: EventL ()
requestShowPigments = parsePigmentsStoreApiEvent Pigments.requestShowPigments

requestShowPigment :: ID -> EventL ()
requestShowPigment = parsePigmentsStoreApiEvent . Pigments.requestShowPigment

requestStorePigment :: ID -> Pigment -> EventL ()
requestStorePigment pid p = parsePigmentsStoreApiEvent (Pigments.requestStorePigment pid p)

requestModifyPigment :: ID -> Pigment -> EventL ()
requestModifyPigment pid p = parsePigmentsStoreApiEvent (Pigments.requestModifyPigment pid p)

requestRemovePigment :: ID -> EventL ()
requestRemovePigment = parsePigmentsStoreApiEvent . Pigments.requestRemovePigment
