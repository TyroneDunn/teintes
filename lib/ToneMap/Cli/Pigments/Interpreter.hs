module ToneMap.Cli.Pigments.Interpreter where

import ToneMap.Cli.Runtime ( Runtime )
import ToneMap.Core.App ( success, failure )
import ToneMap.Core.Pigments.Domain ( Pigment(..) )
import ToneMap.Core.Pigments.Language.Effect
  ( PigmentsStoreControlL
  , PigmentsStoreControlF(..)
  , PigmentsStoreInitialisationL
  , PigmentsStoreInitialisationF(..) )
import ToneMap.Data.File.Pigments.Store
import Control.Monad.Free ( foldFree )
import ToneMap.Cli.Utils
import Data.Either.Validation

interpretPigmentsStoreInitialisationL :: Runtime -> PigmentsStoreInitialisationL a -> IO a
interpretPigmentsStoreInitialisationL runtime script
  = foldFree (interpretPigmentsStoreInitialisationF runtime) script

interpretPigmentsStoreInitialisationF :: Runtime -> PigmentsStoreInitialisationF a -> IO a
interpretPigmentsStoreInitialisationF _runtime (InitialisePigmentsStore _schema next) = do
  return (next ())

interpretPigmentsStoreControlL :: Runtime -> PigmentsStoreControlL a -> IO a
interpretPigmentsStoreControlL runtime script
  = foldFree (interpretPigmentsStoreControlF runtime) script

interpretPigmentsStoreControlF :: Runtime -> PigmentsStoreControlF a -> IO a
interpretPigmentsStoreControlF _runtime (LoadPigments next) = do
  eps <- fileGetPigments pigmentsDat
  return (next eps)

interpretPigmentsStoreControlF _runtime (LoadPigment pid next) = do
  ep <- fileGetPigment pigmentsDat pid
  case ep of
    Right p -> return (next (success (snd p)))
    Left err -> return (next (failure err))
  
interpretPigmentsStoreControlF _runtime (StorePigment pid p next) = do
  res <- fileAddPigment pigmentsDat pid p
  return (next res)
  
interpretPigmentsStoreControlF _runtime (ModifyPigment pid p next) = do
  res <- fileModifyPigment pigmentsDat pid p
  return (next res)

interpretPigmentsStoreControlF _runtime (RemovePigment pid next) = do
  res <- fileRemovePigment pigmentsDat pid
  return (next res)

interpretPigmentsStoreControlF _runtime (ShowPigment p next) = do
  -- TODO - Define pigment formatter
  putStrLn (show p)
  return (next ())

interpretPigmentsStoreControlF _runtime (ShowPigments ps next) = do
  putStrLn (show ps)
  return (next ())

interpretPigmentsStoreControlF _runtime (CheckPigmentExists pid next) = do
  res <- filePigmentExists pigmentsDat pid
  case res of
    Right e -> return (next (Success e))
    Left err -> return (next (Failure [err]))
