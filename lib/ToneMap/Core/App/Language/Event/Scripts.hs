module ToneMap.Core.App.Language.Event.Scripts where

import ToneMap.Core.App.Domain ( ID, RenderRequestData(..) )
import ToneMap.Core.App.Language ( EventL )
--import ToneMap.Core.App.Domain.Render (  )
import qualified ToneMap.Core.Pigments.Language.Event as Pigments
import qualified ToneMap.Core.Input.Language.Event as Input
import qualified ToneMap.Core.Output.Language.Event as Output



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
