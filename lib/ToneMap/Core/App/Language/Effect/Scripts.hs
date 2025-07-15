module ToneMap.Core.App.Language.Effect.Scripts where

import ToneMap.Core.App.Domain ( Error(..), ID, Model, RenderRequestData(..), Result, StoreSchema )
import ToneMap.Core.App.Language.Effect ( EffectF (..), EffectL )
import ToneMap.Core.App.Language.Event ( EventL )
import ToneMap.Core.Input.Language.Effect ( InputAssignmentL, InputControlL )
import qualified ToneMap.Core.Input.Language.Effect as Input
import ToneMap.Core.Output.Language.Effect ( OutputAssignmentL, OutputControlL )
import qualified ToneMap.Core.Output.Language.Effect as Output
import ToneMap.Core.Output.Domain ( View )
import ToneMap.Core.Pigments.Domain ( PigmentsMap , Pigment, PigmentsRenderRequestData(..) ) 
import ToneMap.Core.Pigments.Language.Effect ( PigmentsStoreInitialisationL, PigmentsStoreControlL )
import qualified ToneMap.Core.Pigments.Language.Effect as PE
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

-- App
dispatchEvent :: EventL () -> EffectL ()
dispatchEvent event = Free (DispatchEvent event Pure)

invalidInput :: String -> EffectL ()
invalidInput msg = throwError (InvalidInput msg)

terminateApp :: EffectL ()
terminateApp = Free (TerminateApp Pure)

throwError :: Error -> EffectL ()
throwError err
  = Free (ThrowError err Pure)

unhandledEvent :: EffectL ()
unhandledEvent = throwError UnhandledEvent


-- Render
render :: RenderRequestData -> EffectL ()
render rd = Free (Render rd Pure)

renderError :: Error -> EffectL ()
renderError = render . RenderError

renderModel :: Model -> EffectL ()
renderModel = render . RenderModel

renderView :: View -> EffectL ()
renderView = render . RenderView

renderPigment :: Pigment -> EffectL ()
renderPigment = render . RenderPigmentsData . RequestPigmentRender

renderPigments :: PigmentsMap -> EffectL ()
renderPigments = render . RenderPigmentsData . RequestPigmentsRender


-- Input
evalInputAssignment :: InputAssignmentL a -> EffectL a
evalInputAssignment script = Free (EvalInputAssignment script Pure)

assignInput :: Handle -> EffectL ()
assignInput handle = evalInputAssignment (Input.assignInput handle)

evalInputControl :: InputControlL a -> EffectL a
evalInputControl script = Free (EvalInputControl script Pure)

startListening :: EffectL ()
startListening = evalInputControl Input.startListening

stopListening :: EffectL ()
stopListening = evalInputControl Input.stopListening


-- Output
evalOutputAssignment :: OutputAssignmentL a -> EffectL a
evalOutputAssignment script
  = Free (EvalOutputAssignment script Pure)

assignOutput :: Handle -> EffectL ()
assignOutput handle = evalOutputAssignment (Output.assignOutput handle)

evalOutputControl :: OutputControlL a -> EffectL a
evalOutputControl script = Free (EvalOutputControl script Pure)

putView :: View -> EffectL ()
putView view = evalOutputControl (Output.putView view)


-- Pigments Store
evalPigmentsStoreInitialisation :: PigmentsStoreInitialisationL a -> EffectL a
evalPigmentsStoreInitialisation script = Free (EvalPigmentsStoreInitialisation script Pure)

initPigmentsStore :: StoreSchema -> EffectL ()
initPigmentsStore schema = evalPigmentsStoreInitialisation (PE.initPigmentsStore schema)

evalPigmentsStoreControl :: PigmentsStoreControlL a -> EffectL a
evalPigmentsStoreControl script = Free (EvalPigmentsStoreControl script Pure)

loadPigments :: EffectL (Result PigmentsMap)
loadPigments = evalPigmentsStoreControl (PE.loadPigments)

loadPigment :: ID -> EffectL (Result Pigment)
loadPigment pid = evalPigmentsStoreControl (PE.loadPigment pid)

storePigment :: ID -> Pigment -> EffectL (Result ())
storePigment pid pigment = evalPigmentsStoreControl (PE.storePigment pid pigment)

displayPigment :: ID -> EffectL ()
displayPigment pid = do
  ep <- loadPigment pid
  case ep of
    Left  err -> throwError err
    Right p   -> renderPigment p

displayPigments :: EffectL ()
displayPigments = do
  eps <- loadPigments
  case eps of
    Left  err -> throwError err
    Right ps  -> renderPigments ps

savePigment :: ID -> Pigment -> EffectL ()
savePigment pid p = do
  eresult <- storePigment pid p 
  case eresult of
    Left err -> throwError err
    Right _  -> renderPigment p


-- ...
-- modify pigment, removePigment
