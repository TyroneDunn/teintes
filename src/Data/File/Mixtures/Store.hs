{-# LANGUAGE BlockArguments #-}
module Data.File.Mixtures.Store
  ( mkFileMixturesStore
  , fileGetMixtures
  , fileGetMixture
  , fileAddMixture
  , fileModifyMixture
  , fileRemoveMixture
  , fileMixtureExists
  ) where

import Core.Mixtures.Domain
  ( Mixture
  , GetMixtures
  , GetMixture
  , AddMixture
  , ModifyMixture
  , RemoveMixture
  , MixtureExists
  , MixturesStore(..)
  , MixtureMap
  , deleteMixture
  , insertMixture
  , lookupMixture
  , updateMixture
  )
import Data.File.Utils (fRead, fWrite)
import Common.Result (Result, AppError(..))
import Control.Monad.Trans.Except (ExceptT(..), runExceptT)
import Control.Monad.Except
import Text.Read (readEither)

fileGetMixtures :: FilePath -> GetMixtures
fileGetMixtures fp = runExceptT do
  msData <- ExceptT (fRead fp)
  let eMs = readEither msData :: Either String MixtureMap
  case eMs of
    Left e   -> throwError (IOError "Failed to parse mixtures data.")
    Right ms -> return ms

fileGetMixture :: FilePath -> GetMixture
fileGetMixture fp id = runExceptT do
  ms <- ExceptT (fileGetMixtures fp)
  m  <- liftEither (lookupMixture id ms)
  return (id, m)

fileAddMixture :: FilePath -> AddMixture
fileAddMixture fp id m = runExceptT do
  ms  <- ExceptT (fileGetMixtures fp)
  ms' <- liftEither (insertMixture id m ms)
  ExceptT (writeMixtures fp ms')

fileModifyMixture :: FilePath -> ModifyMixture
fileModifyMixture fp id m = runExceptT do
  ms  <- ExceptT (fileGetMixtures fp)
  ms' <- liftEither (updateMixture id m ms)
  ExceptT (writeMixtures fp ms')

fileRemoveMixture :: FilePath -> RemoveMixture
fileRemoveMixture fp id = runExceptT do
  ms  <- ExceptT (fileGetMixtures fp)
  ms' <- liftEither (deleteMixture id ms)
  ExceptT (writeMixtures fp ms')

fileMixtureExists :: FilePath -> MixtureExists
fileMixtureExists fp id = runExceptT do
  ms  <- ExceptT (fileGetMixtures fp)
  case lookupMixture id ms of
    Left  _ -> return False
    Right _ -> return True

writeMixtures :: FilePath -> MixtureMap -> IO (Result ())
writeMixtures fp ms = fWrite fp (show ms)

mkFileMixturesStore :: FilePath -> MixturesStore
mkFileMixturesStore fp =
   MixturesStore
     (fileGetMixtures fp)
     (fileGetMixture fp)
     (fileAddMixture fp)
     (fileModifyMixture fp)
     (fileRemoveMixture fp)
     (fileMixtureExists fp)
