module ToneMap.Core.App.Language.Event.Scripts where

import ToneMap.Core.App.Domain ( Error, ID, RenderRequestData(..) )
import ToneMap.Core.App.Language.Event ( EventL, EventF(..) )
import ToneMap.Core.Pigments.Domain ( Pigment )
import qualified ToneMap.Core.Mixtures.Language.Event as Mixtures
import qualified ToneMap.Core.Pigments.Language.Event as Pigments
import qualified ToneMap.Core.Input.Language.Event as Input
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

parsePigmentsStoreDecl :: Pigments.PigmentsStoreDeclarationL () -> EventL ()
parsePigmentsStoreDecl script = Free (ParsePigmentsStoreDeclaration script Pure)

parsePigmentsStoreApiEvent :: Pigments.PigmentsStoreApiL () -> EventL ()
parsePigmentsStoreApiEvent script = Free (ParsePigmentsStoreApiEvent script Pure)

parsePigmentsStoreEvent :: Pigments.PigmentsStoreEventL () -> EventL ()
parsePigmentsStoreEvent script = Free (ParsePigmentsStoreEvent script Pure)

parseMixturesStoreDecl :: Mixtures.MixturesStoreDeclarationL () -> EventL ()
parseMixturesStoreDecl script = Free (ParseMixturesStoreDeclaration script Pure)


-- App Events
errorOccurred :: Error -> EventL ()
errorOccurred err = Free (ErrorOccurred err Pure)

requestRender :: RenderRequestData -> EventL ()
requestRender rd = Free (RenderRequest rd Pure)

requestTerminateApp :: EventL ()
requestTerminateApp = Free (TerminateAppRequest Pure)

provideStdInitSequence :: EventL ()
provideStdInitSequence = do
  provideStdIO
  requestStartListening

provideStdIO :: EventL ()
provideStdIO = do
  input stdin
  output stdout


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


-- Mixtures Events
declareMixturesFileStore :: FilePath -> EventL ()
declareMixturesFileStore fp = parseMixturesStoreDecl (Mixtures.declareMixturesFileStore fp)
