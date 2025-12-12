module Teintes.InternalDSL.Pigments.Interpreter where

import Teintes.Core.App
import Teintes.Core.Pigments
import Teintes.InternalDSL.Pigments.Effect
import Teintes.Data.File.Pigments.Store
import Teintes.InternalDSL.Utils
import Control.Monad.Free
import Data.Map ( toList )

interpretPigmentsStoreControlL :: PigmentsStoreControlL a -> IO a
interpretPigmentsStoreControlL script
  = foldFree interpretPigmentsStoreControlF script

interpretPigmentsStoreControlF :: PigmentsStoreControlF a -> IO a
interpretPigmentsStoreControlF (LoadPigments next) = do
  eps <- fileGetPigments pigmentsDat
  return (next eps)

interpretPigmentsStoreControlF (LoadPigment pid next) = do
  ep <- fileGetPigment pigmentsDat pid
  case ep of
    Right p -> return (next (success (snd p)))
    Left err -> return (next (failure err))
  
interpretPigmentsStoreControlF (StorePigment pid p next) = do
  res <- fileAddPigment pigmentsDat pid p
  return (next res)
  
interpretPigmentsStoreControlF (ModifyPigment pid p next) = do
  res <- fileModifyPigment pigmentsDat pid p
  return (next res)

interpretPigmentsStoreControlF (RemovePigment pid next) = do
  res <- fileRemovePigment pigmentsDat pid
  return (next res)

interpretPigmentsStoreControlF (ShowPigment pid p next) = do
  putStrLn (formatPigment pid p)
  return (next ())

interpretPigmentsStoreControlF (ShowPigments ps next) = do
  mapM_ (\(pid, p) -> putStrLn (formatPigment pid p)) (toList ps)
  return (next ())

interpretPigmentsStoreControlF (CheckPigmentExists pid next) = do
  res <- filePigmentExists pigmentsDat pid
  case res of
    Right e -> return (next (Success e))
    Left err -> return (next (Failure [err]))

formatPigment :: ID -> Pigment -> String
formatPigment pid (Pigment name code man ser) =
     "Pigment '" ++ getID pid ++ "'\n"
  ++ "  Name: " ++ name ++ "\n"
  ++ "  Code: " ++ code ++ "\n"
  ++ "  Manufacturer: " ++ man ++ "\n"
  ++ "  Series: " ++ ser
