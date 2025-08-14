module Teintes.Cli.Mixtures.Interpreter where

import Teintes.Cli.Runtime ( Runtime )
import Teintes.Cli.Utils
import Teintes.Core.App
import Teintes.Core.Mixtures.Domain
import Teintes.Core.Mixtures.Language.Effect
import Teintes.Data.File.Mixtures.Store
import Control.Monad.Free
import Data.Either.Validation
import Data.Map ( toList )

interpretMixturesStoreControlL :: Runtime -> MixturesStoreControlL a -> IO a
interpretMixturesStoreControlL runtime script
  = foldFree (interpretMixturesStoreControlF runtime) script

interpretMixturesStoreControlF :: Runtime -> MixturesStoreControlF a -> IO a
interpretMixturesStoreControlF _runtime (LoadMixtures next) = do
  ems <- fileGetMixtures mixturesDat
  return (next ems)

interpretMixturesStoreControlF _runtime (LoadMixture mid next) = do
  ems <- fileGetMixture mixturesDat mid
  case ems of
    Right (_, ms) -> return (next (success ms))
    Left err -> return (next (failure err))

interpretMixturesStoreControlF _runtime (StoreMixture mid m next) = do
  res <- fileAddMixture mixturesDat mid m
  return (next res)

interpretMixturesStoreControlF _runtime (RemoveMixture mid next) = do
  res <- fileRemoveMixture mixturesDat mid
  return (next res)

interpretMixturesStoreControlF _runtime (ShowMixture mid m next) = do
  putStr (formatMixture mid m)
  return (next ())

interpretMixturesStoreControlF _runtime (ShowMixtures ms next) = do
  putStr (formatMixtures ms)
  return (next ())

interpretMixturesStoreControlF _runtime (AppendMixtureUnit mid mu next) = do
  res <- fileAppendMixtureUnit mixturesDat mid mu 
  return (next res)

interpretMixturesStoreControlF _runtime (CheckMixtureExists mid next) = do
  res <- fileMixtureExists mixturesDat mid
  return (next (mapToValidation res))
  where
    mapToValidation (Right x) = Success x
    mapToValidation (Left x) = Failure [x]

interpretMixturesStoreControlF _runtime (MixturesDependOnMixture mid next) = do
  ems <- fileGetMixtures mixturesDat
  case ems of
    Right ms -> do
      let isDependedUpon = elem mid $ map (\(MUMixture id) -> id) $ filter isMixture $ map muType $ concat $ map snd $ toList ms
      return (next (Success isDependedUpon))
    Left err -> return (next (Failure [err]))
  where
    isMixture (MUMixture _) = True
    isMixture _ = False


interpretMixturesStoreControlF _runtime (MixturesDependOnPigment pid next) = do
  ems <- fileGetMixtures mixturesDat
  case ems of
    Right ms -> do
      let isDependedUpon = elem pid $ map (\(MUPigment id) -> id) $ filter isPigment $ map muType $ concat $ map snd $ toList ms
      return (next (Success isDependedUpon))
    Left err -> return (next (Failure [err]))
  where
    isPigment (MUPigment _) = True
    isPigment _ = False

formatMixtures :: MixturesMap -> String
formatMixtures ms = foldl (<>) "" $ map (\(mid,m) -> formatMixture mid m) $ toList ms

formatMixture :: ID -> Mixture -> String
formatMixture mid mus =
     "Mixture '" ++ getID mid ++ "'\n"
  ++ (foldl (<>) "" (map formatMixtureUnit mus))

formatMixtureUnit :: MixtureUnit -> String
formatMixtureUnit (MixtureUnit (MUMixture mid) q) =
  "  " ++ show q ++ ": " ++ "Mixture '" ++ getID mid ++ "'\n"
formatMixtureUnit (MixtureUnit (MUPigment pid) q) =
  "  " ++ show q ++ ": " ++ "Pigment '" ++ getID pid ++ "'\n"
