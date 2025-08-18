module Teintes.Core.App.Language.Event.Scripts where

import Teintes.Core.App.Domain
import Teintes.Core.App.Language.Event
import Teintes.Core.Colours.Domain ( Colour )
import qualified Teintes.Core.Colours.Language.Event as Colours
import Teintes.Core.Mixtures.Domain ( Mixture, MixtureUnit )
import qualified Teintes.Core.Mixtures.Language.Event as Mixtures
import Teintes.Core.Pigments.Domain ( Pigment )
import qualified Teintes.Core.Pigments.Language.Event as Pigments
import Control.Monad.Free ( Free(..) )

parseColoursStore :: Colours.ColoursStoreL () -> EventL ()
parseColoursStore script = Free (ParseColoursStore script Pure)

parseColoursStoreApi :: Colours.ColoursStoreApiL () -> EventL ()
parseColoursStoreApi = parseColoursStore . Colours.parseColoursStoreApi

parseMixturesStore :: Mixtures.MixturesStoreL () -> EventL ()
parseMixturesStore script = Free (ParseMixturesStore script Pure)

parseMixturesStoreApi :: Mixtures.MixturesStoreApiL () -> EventL ()
parseMixturesStoreApi = parseMixturesStore . Mixtures.parseMixturesStoreApi

parsePigmentsStore :: Pigments.PigmentsStoreL () -> EventL ()
parsePigmentsStore script = Free (ParsePigmentsStore script Pure)

parsePigmentsStoreApi :: Pigments.PigmentsStoreApiL () -> EventL ()
parsePigmentsStoreApi = parsePigmentsStore . Pigments.parsePigmentsStoreApi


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


requestShowPigments :: EventL ()
requestShowPigments = parsePigmentsStoreApi Pigments.requestShowPigments

requestShowPigment :: ID -> EventL ()
requestShowPigment = parsePigmentsStoreApi . Pigments.requestShowPigment

requestStorePigment :: ID -> Pigment -> EventL ()
requestStorePigment pid p = parsePigmentsStoreApi (Pigments.requestStorePigment pid p)

requestModifyPigment :: ID -> Pigment -> EventL ()
requestModifyPigment pid p = parsePigmentsStoreApi (Pigments.requestModifyPigment pid p)

requestRemovePigment :: ID -> EventL ()
requestRemovePigment = parsePigmentsStoreApi . Pigments.requestRemovePigment
