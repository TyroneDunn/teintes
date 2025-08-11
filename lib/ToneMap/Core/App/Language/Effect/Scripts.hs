module ToneMap.Core.App.Language.Effect.Scripts where

import ToneMap.Core.App.Domain ( Error(..), ID, RenderRequestData(..), Result, StoreSchema )
import ToneMap.Core.App.Language.Effect ( EffectF (..), EffectL )
import ToneMap.Core.App.Language.Event ( EventL )
import ToneMap.Core.Input.Language.Effect ( InputAssignmentL, InputControlL )
import qualified ToneMap.Core.Input.Language.Effect as Input
import ToneMap.Core.Output.Language.Effect ( OutputAssignmentL )
import qualified ToneMap.Core.Output.Language.Effect as Output
import ToneMap.Core.Output.Domain ( View )
import ToneMap.Core.Colours.Domain ( Colour, ColoursMap )
import ToneMap.Core.Colours.Language.Effect ( ColoursStoreControlL )
import qualified ToneMap.Core.Colours.Language.Effect as CE
import ToneMap.Core.Mixtures.Domain
import ToneMap.Core.Mixtures.Language.Effect ( MixturesStoreControlL )
import qualified ToneMap.Core.Mixtures.Language.Effect as ME
import ToneMap.Core.Pigments.Domain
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

modifyPigment :: ID -> Pigment -> EffectL (Result ())
modifyPigment pid pigment = evalPigmentsStoreControl (PE.modifyPigment pid pigment)

removePigment :: ID -> EffectL (Result ())
removePigment pid = evalPigmentsStoreControl (PE.removePigment pid)

showPigment :: Pigment -> EffectL ()
showPigment = evalPigmentsStoreControl . PE.showPigment

showPigments :: PigmentsMap -> EffectL ()
showPigments = evalPigmentsStoreControl . PE.showPigments

pigmentExists :: ID -> EffectL (Result Bool)
pigmentExists = evalPigmentsStoreControl . PE.checkPigmentExists

addPigmentWorkflow :: ID -> Pigment -> EffectL ()
addPigmentWorkflow pid p = do
  eresult <- storePigment pid p 
  case eresult of
    Right _  -> return ()
    Left err -> throwError err

removePigmentWorkflow :: ID -> EffectL ()
removePigmentWorkflow pid = do
  eresult <- removePigment pid
  case eresult of
    Right _  -> return ()
    Left err -> throwError err
    
modifyPigmentWorkflow :: ID -> Pigment -> EffectL ()
modifyPigmentWorkflow pid p = do
  eres <- modifyPigment pid p
  case eres of
    Right _ -> return ()
    Left err -> throwError err

showPigmentWorkflow :: ID -> EffectL ()
showPigmentWorkflow pid = do
  ep <- loadPigment pid
  case ep of
    Right p -> showPigment p
    Left err -> throwError err

showPigmentsWorkflow :: EffectL ()
showPigmentsWorkflow = do
  eps <- loadPigments
  case eps of
    Right ps -> showPigments ps
    Left err -> throwError err


-- Mixtures
evalMixturesStoreControl :: MixturesStoreControlL a -> EffectL a
evalMixturesStoreControl script = Free (EvalMixturesStoreControl script Pure)

loadMixtures :: EffectL (Result MixturesMap)
loadMixtures = evalMixturesStoreControl ME.loadMixtures

loadMixture :: ID -> EffectL (Result Mixture)
loadMixture = evalMixturesStoreControl . ME.loadMixture

storeMixture :: ID -> Mixture -> EffectL (Result ())
storeMixture mid mixture = evalMixturesStoreControl (ME.storeMixture mid mixture)

removeMixture :: ID -> EffectL (Result ())
removeMixture = evalMixturesStoreControl . ME.removeMixture

showMixture :: Mixture -> EffectL ()
showMixture = evalMixturesStoreControl . ME.showMixture

showMixtures :: MixturesMap -> EffectL ()
showMixtures = evalMixturesStoreControl . ME.showMixtures

appendMixtureUnit :: ID -> MixtureUnit -> EffectL (Result ()) 
appendMixtureUnit mid mu = evalMixturesStoreControl (ME.appendMixtureUnit mid mu)

addMixtureWorkflow :: ID -> Mixture -> EffectL ()
addMixtureWorkflow mid m = do
  eresult <- storeMixture mid m 
  case eresult of
    Right _  -> return ()
    Left err -> throwError err

removeMixtureWorkflow :: ID -> EffectL ()
removeMixtureWorkflow mid = do
  eresult <- removeMixture mid
  case eresult of
    Right _  -> return ()
    Left err -> throwError err
    
showMixtureWorkflow :: ID -> EffectL ()
showMixtureWorkflow mid = do
  em <- loadMixture mid
  case em of
    Right m -> showMixture m
    Left err -> throwError err

showMixturesWorkflow :: EffectL ()
showMixturesWorkflow = do
  ems <- loadMixtures
  case ems of
    Right ms -> showMixtures ms
    Left err -> throwError err

appendMixtureUnitWorkflow :: ID -> MixtureUnit -> EffectL ()
appendMixtureUnitWorkflow mid mu = do
  eresult <- appendMixtureUnit mid mu
  case eresult of
    Right _  -> return ()
    Left err -> throwError err


-- Colours Store
evalColoursStoreControl :: ColoursStoreControlL a -> EffectL a
evalColoursStoreControl script = Free (EvalColoursStoreControl script Pure)

loadColours :: EffectL (Result ColoursMap)
loadColours = evalColoursStoreControl (CE.loadColours)

loadColour :: ID -> EffectL (Result Colour)
loadColour cid = evalColoursStoreControl (CE.loadColour cid)

storeColour :: ID -> Colour -> EffectL (Result ())
storeColour cid colour = evalColoursStoreControl (CE.storeColour cid colour)

modifyColour :: ID -> Colour -> EffectL (Result ())
modifyColour cid colour = evalColoursStoreControl (CE.modifyColour cid colour)

removeColour :: ID -> EffectL (Result ())
removeColour cid = evalColoursStoreControl (CE.removeColour cid)

showColour :: Colour -> EffectL ()
showColour = evalColoursStoreControl . CE.showColour

showColours :: ColoursMap -> EffectL ()
showColours = evalColoursStoreControl . CE.showColours

addColourWorkflow :: ID -> Colour -> EffectL ()
addColourWorkflow cid c = do
  eresult <- storeColour cid c 
  case eresult of
    Right _  -> return ()
    Left err -> throwError err

removeColourWorkflow :: ID -> EffectL ()
removeColourWorkflow cid = do
  eresult <- removeColour cid
  case eresult of
    Right _  -> return ()
    Left err -> throwError err
    
modifyColourWorkflow :: ID -> Colour -> EffectL ()
modifyColourWorkflow cid c = do
  eres <- modifyColour cid c
  case eres of
    Right _ -> return ()
    Left err -> throwError err

showColourWorkflow :: ID -> EffectL ()
showColourWorkflow cid = do
  ec <- loadColour cid
  case ec of
    Right c -> showColour c
    Left err -> throwError err

showColoursWorkflow :: EffectL ()
showColoursWorkflow = do
  ecs <- loadColours
  case ecs of
    Right cs -> showColours cs
    Left err -> throwError err
