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

d :: FilePath
d = dataDir ++ "pigments.dat"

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
  eps <- fileGetPigments d
  return (next eps)

interpretPigmentsStoreControlF _runtime (LoadPigment pid next) = do
  ep <- fileGetPigment d pid
  case ep of
    Right p -> return (next (success (snd p)))
    Left err -> return (next (failure err))
  
interpretPigmentsStoreControlF _runtime (StorePigment pid p next) = do
  res <- fileAddPigment d pid p
  return (next res)
  
interpretPigmentsStoreControlF _runtime (ModifyPigment pid p next) = do
  res <- fileModifyPigment d pid p
  return (next res)

interpretPigmentsStoreControlF _runtime (RemovePigment pid next) = do
  res <- fileRemovePigment d pid
  return (next res)

interpretPigmentsStoreControlF _runtime (ShowPigment p next) = do
  -- TODO - Define pigment formatter
  putStrLn (show p)
  return (next ())

interpretPigmentsStoreControlF _runtime (ShowPigments ps next) = do
  putStrLn (show ps)
  return (next ())
