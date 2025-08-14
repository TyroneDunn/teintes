module ToneMap.Core.App.Language.Effect.Scripts where

import ToneMap.Core.App.Domain ( Error(..), ID, getID, RenderRequestData(..), Result, StoreSchema )
import ToneMap.Core.App.Language.Effect ( EffectF (..), EffectL )
import ToneMap.Core.App.Language.Event ( EventL )
import ToneMap.Core.Input.Language.Effect ( InputAssignmentL, InputControlL )
import qualified ToneMap.Core.Input.Language.Effect as Input
import ToneMap.Core.Output.Language.Effect ( OutputAssignmentL )
import qualified ToneMap.Core.Output.Language.Effect as Output
import ToneMap.Core.Output.Domain ( View )
import ToneMap.Core.Colours.Domain ( Colour, ColoursMap )
import qualified ToneMap.Core.Colours.Domain as C ( Colour(..) )
import ToneMap.Core.Colours.Language.Effect ( ColoursStoreControlL )
import qualified ToneMap.Core.Colours.Language.Effect as CE
import ToneMap.Core.Mixtures.Domain
import ToneMap.Core.Mixtures.Language.Effect ( MixturesStoreControlL )
import qualified ToneMap.Core.Mixtures.Language.Effect as ME
import ToneMap.Core.Pigments.Domain
import ToneMap.Core.Pigments.Language.Effect ( PigmentsStoreInitialisationL, PigmentsStoreControlL )
import qualified ToneMap.Core.Pigments.Language.Effect as PE
import Control.Monad.Free ( Free(..) )
import Data.Either.Validation
import System.IO ( Handle )
import Data.List ( intercalate )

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

showPigment :: ID -> Pigment -> EffectL ()
showPigment pid p = evalPigmentsStoreControl (PE.showPigment pid p)

showPigments :: PigmentsMap -> EffectL ()
showPigments = evalPigmentsStoreControl . PE.showPigments

checkPigmentExists :: ID -> EffectL (Validation [Error] Bool)
checkPigmentExists = evalPigmentsStoreControl . PE.checkPigmentExists

addPigmentWorkflow :: ID -> Pigment -> EffectL ()
addPigmentWorkflow pid p = do
  pe <- checkPigmentExists pid
  case pe of
    Success exists -> do
      if not exists
        then do eresult <- storePigment pid p
                case eresult of
                  Right _  -> return ()
                  Left err -> throwError err
        else throwError (ResourceAlreadyExists ("Pigment '" ++ getID pid ++ "' already exists"))
    Failure errs -> mapM_ throwError errs

removePigmentWorkflow :: ID -> EffectL ()
removePigmentWorkflow pid = do
  csDep <- coloursDependOnPigment pid
  msDep <- mixturesDependOnPigment pid
  case (csDep, msDep) of
    (Success False, Success False) -> do
      eresult <- removePigment pid
      case eresult of
        Right _  -> return ()
        Left err -> throwError err
    (Success True, _) -> throwError (InvalidInput ("Pigment '" ++ getID pid ++ "' is depended upon by colours"))
    (_, Success True) -> throwError (InvalidInput ("Pigment '" ++ getID pid ++ "' is depended upon by mixtures"))
    (_,_) -> throwError (InvalidInput ("Internal error")) -- TODO - Improve error handling, push failure to user

modifyPigmentWorkflow :: ID -> Pigment -> EffectL ()
modifyPigmentWorkflow pid p = do
  pe <- checkPigmentExists pid
  case pe of
    Success exists -> do
      if exists
        then do eres <- modifyPigment pid p
                case eres of
                  Right _ -> return ()
                  Left err -> throwError err
        else throwError (ResourceNotFound ("Pigment '" ++ getID pid ++ "' not found"))
    Failure errs -> mapM_ throwError errs

showPigmentWorkflow :: ID -> EffectL ()
showPigmentWorkflow pid = do
  ep <- loadPigment pid
  case ep of
    Right p -> showPigment pid p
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

showMixture :: ID -> Mixture -> EffectL ()
showMixture mid m = evalMixturesStoreControl (ME.showMixture mid m)

showMixtures :: MixturesMap -> EffectL ()
showMixtures = evalMixturesStoreControl . ME.showMixtures

appendMixtureUnit :: ID -> MixtureUnit -> EffectL (Result ()) 
appendMixtureUnit mid mu = evalMixturesStoreControl (ME.appendMixtureUnit mid mu)

checkMixtureExists :: ID -> EffectL (Validation [Error] Bool)
checkMixtureExists = evalMixturesStoreControl . ME.checkMixtureExists

mixturesDependOnMixture :: ID -> EffectL (Validation [Error] Bool)
mixturesDependOnMixture = evalMixturesStoreControl . ME.mixturesDependOnMixture

mixturesDependOnPigment :: ID -> EffectL (Validation [Error] Bool)
mixturesDependOnPigment = evalMixturesStoreControl . ME.mixturesDependOnPigment

mixtureUnitComponentExists :: MixtureUnit -> EffectL (Validation [Error] Bool)
mixtureUnitComponentExists (MixtureUnit (MUPigment pid) _) = checkPigmentExists pid
mixtureUnitComponentExists (MixtureUnit (MUMixture mid) _) = checkMixtureExists mid

mixtureUnitComponentsExist :: Mixture -> EffectL (Validation [Error] [Bool])
mixtureUnitComponentsExist mus = do
  res <- traverse mixtureUnitComponentExists mus
  pure (sequenceA res)

addMixtureWorkflow :: ID -> Mixture -> EffectL ()
addMixtureWorkflow mid m = do
  e <- mixtureUnitComponentsExist m
  case e of
    Failure errs -> mapM_ throwError errs
    Success musExist -> do
      if all id musExist
        then do
          eresult <- storeMixture mid m
          case eresult of
            Right _  -> return ()
            Left err -> throwError err
        else throwError (ResourceNotFound ("Mixture unit(s) not found: " ++ (nonExistingMixtureUnits m musExist)))

nonExistingMixtureUnits :: Mixture -> [Bool] -> String
nonExistingMixtureUnits mus muse
  = intercalate "," $ map muid $ map muType $ map (\i -> mus!!i) $ map snd $ filter (\x -> fst x == False) $ zip muse [0..]
  where
    muid :: MixtureUnitType -> String
    muid (MUPigment pid) = getID pid
    muid (MUMixture mid) = getID mid

removeMixtureWorkflow :: ID -> EffectL ()
removeMixtureWorkflow mid = do
  csDep <- coloursDependOnMixture mid
  msDep <- mixturesDependOnMixture mid
  case (csDep, msDep) of
    (Success False, Success False) -> do
      eresult <- removeMixture mid
      case eresult of
        Right _  -> return ()
        Left err -> throwError err
    (Success True, _) -> throwError (InvalidInput ("Mixture '" ++ getID mid ++ "' is depended upon by colours"))
    (_, Success True) -> throwError (InvalidInput ("Mixture '" ++ getID mid ++ "' is depended upon by mixtures"))
    (_,_) -> throwError (InvalidInput ("Internal error")) -- TODO - Improve error handling, push failure to user
    
showMixtureWorkflow :: ID -> EffectL ()
showMixtureWorkflow mid = do
  em <- loadMixture mid
  case em of
    Right m -> showMixture mid m
    Left err -> throwError err

showMixturesWorkflow :: EffectL ()
showMixturesWorkflow = do
  ems <- loadMixtures
  case ems of
    Right ms -> showMixtures ms
    Left err -> throwError err

-- God, so ugly
-- TODO - clean up definition
appendMixtureUnitWorkflow :: ID -> MixtureUnit -> EffectL ()
appendMixtureUnitWorkflow mid mu = do
  me <- checkMixtureExists mid
  case me of
    Success e -> do
      if e
        then do
          mue <- mixtureUnitComponentExists mu
          case mue of
            Success e -> do
              if e
                then do eresult <- appendMixtureUnit mid mu
                        case eresult of
                          Right _  -> return ()
                          Left err -> throwError err
                else throwError (ResourceNotFound (muNotFoundError mu))
            Failure errs -> mapM_ throwError errs
        else throwError (ResourceNotFound ("Mixture '" ++ getID mid ++ "' not found"))
    Failure errs -> mapM_ throwError errs
  where
    muNotFoundError :: MixtureUnit -> String
    muNotFoundError (MixtureUnit (MUPigment pid) _) = "Pigment '" ++ getID pid ++ "' not found"
    muNotFoundError (MixtureUnit (MUMixture mid) _) = "Mixture '" ++ getID mid ++ "' not found"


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

showColour :: ID -> Colour -> EffectL ()
showColour cid c = evalColoursStoreControl (CE.showColour cid c)

showColours :: ColoursMap -> EffectL ()
showColours = evalColoursStoreControl . CE.showColours

coloursDependOnMixture :: ID -> EffectL (Validation [Error] Bool)
coloursDependOnMixture = evalColoursStoreControl . CE.coloursDependOnMixture

coloursDependOnPigment :: ID -> EffectL (Validation [Error] Bool)
coloursDependOnPigment = evalColoursStoreControl . CE.coloursDependOnPigment

addColourWorkflow :: ID -> Colour -> EffectL ()
addColourWorkflow cid c@(C.Pure pid) = do
  pe <- checkPigmentExists pid
  case pe of
    Success True -> do
      eresult <- storeColour cid c
      case eresult of
        Right _  -> return ()
        Left err -> throwError err
    Success False -> throwError (ResourceNotFound ("Pigment '" ++ getID pid ++ "' not found"))
    Failure errs -> mapM_ throwError errs

addColourWorkflow cid c@(C.Impure mid) = do
  me <- checkMixtureExists mid
  case me of
    Success True -> do
      eresult <- storeColour cid c
      case eresult of
        Right _  -> return ()
        Left err -> throwError err
    Success False -> throwError (ResourceNotFound ("Mixture '" ++ getID mid ++ "' not found"))
    Failure errs -> mapM_ throwError errs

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
    Right c -> showColour cid c
    Left err -> throwError err

showColoursWorkflow :: EffectL ()
showColoursWorkflow = do
  ecs <- loadColours
  case ecs of
    Right cs -> showColours cs
    Left err -> throwError err
