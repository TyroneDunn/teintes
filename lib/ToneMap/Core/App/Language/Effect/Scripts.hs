module ToneMap.Core.App.Language.Effect.Scripts where

-- TODO - Move App.Domain.Redner to Domain module interface
import ToneMap.Core.App.Domain ( Error(..), ID, Result, StoreSchema )
import ToneMap.Core.App.Domain.Render
import ToneMap.Core.App.Language.Effect ( EffectF (..), EffectL(..) )
import ToneMap.Core.App.Language.Event ( EventL )

import ToneMap.Core.Input.Language.Effect ( InputAssignmentL, InputControlL )
import qualified ToneMap.Core.Input.Language.Effect as Input

import ToneMap.Core.Output.Language.Effect ( OutputAssignmentL )
import qualified ToneMap.Core.Output.Language.Effect as Output

import ToneMap.Core.Pigments.Domain ( PigmentsMap , Pigment )
import ToneMap.Core.Pigments.Language.Effect
  ( PigmentsStoreInitialisationL, PigmentsStoreControlL )
import qualified ToneMap.Core.Pigments.Language.Effect as PE

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

-- App
dispatchEvent :: EventL () -> EffectL ()
dispatchEvent event = EffectL (Free (DispatchEvent event Pure))

empty :: EffectL ()
empty = EffectL (Free (Empty Pure))

invalidInput :: String -> EffectL ()
invalidInput msg = throwError (InvalidInput msg)

render :: RenderRequestData -> EffectL ()
render rd = EffectL (Free (Render rd Pure))

renderPigment :: Pigment -> EffectL ()
renderPigment p = EffectL (Free (Render (RenderPigment p) Pure))

renderPigments :: PigmentsMap -> EffectL ()
renderPigments ps = EffectL (Free (Render (RenderPigments ps) Pure))

terminateApp :: EffectL ()
terminateApp = EffectL (Free (TerminateApp Pure))

throwError :: Error -> EffectL ()
throwError err
  = EffectL (Free (ThrowError err Pure))

unhandledEvent :: EffectL ()
unhandledEvent = throwError UnhandledEvent


-- Input
evalInputAssignment :: InputAssignmentL a -> EffectL a
evalInputAssignment script
  = EffectL (Free (EvalInputAssignment script Pure))

assignInput :: Handle -> EffectL ()
assignInput handle = evalInputAssignment (Input.assignInput handle)

evalInputControl :: InputControlL a -> EffectL a
evalInputControl script
  = EffectL (Free (EvalInputControl script Pure))

startListening :: EffectL ()
startListening = evalInputControl Input.startListening

stopListening :: EffectL ()
stopListening = evalInputControl Input.stopListening


-- Output
evalOutputAssignment :: OutputAssignmentL a -> EffectL a
evalOutputAssignment script
  = EffectL (Free (EvalOutputAssignment script Pure))

assignOutput :: Handle -> EffectL ()
assignOutput handle = evalOutputAssignment (Output.assignOutput handle)


-- Pigments Store
evalPigmentsStoreInitialisation :: PigmentsStoreInitialisationL a -> EffectL a
evalPigmentsStoreInitialisation script
  = EffectL (Free (EvalPigmentsStoreInitialisation script Pure))

initPigmentsStore :: StoreSchema -> EffectL ()
initPigmentsStore schema = evalPigmentsStoreInitialisation (PE.initPigmentsStore schema)

evalPigmentsStoreControl :: PigmentsStoreControlL a -> EffectL a
evalPigmentsStoreControl script
  = EffectL (Free (EvalPigmentsStoreControl script Pure))

loadPigments :: EffectL (Result PigmentsMap)
loadPigments = evalPigmentsStoreControl (PE.loadPigments)

loadPigment :: ID -> EffectL (Result Pigment)
loadPigment pid = evalPigmentsStoreControl (PE.loadPigment pid)

storePigment :: ID -> Pigment -> EffectL ()
storePigment pid pigment = do
  evalPigmentsStoreControl (PE.storePigment pid pigment)


loadPutPigment :: ID -> EffectL ()
loadPutPigment pid = do
  ep <- loadPigment pid
  case ep of
    Left  err -> throwError err
    Right p   -> render (RenderPigment p)

loadPutPigments :: EffectL ()
loadPutPigments = do
  eps <- loadPigments
  case eps of
    Left  err -> throwError err
    Right ps  -> render (RenderPigments ps)
