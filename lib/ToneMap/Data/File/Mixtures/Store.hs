{-# LANGUAGE BlockArguments #-}
module ToneMap.Data.File.Mixtures.Store
  ( mkFileMixturesStore
  , fileGetMixtures
  , fileGetMixture
  , fileAddMixture
  , fileModifyMixture
  , fileRemoveMixture
  , fileMixtureExists
  , fileAppendMixtureUnit
  ) where

import ToneMap.Core.Mixtures.Domain
import ToneMap.Data.File.IO (fRead, fWrite)
import ToneMap.Core.App.Domain
import Control.Monad.Trans.Except (ExceptT(..), runExceptT)
import Control.Monad.Except
import Text.Read (readEither)
import Data.Map ( adjust )

fileGetMixtures :: FilePath -> GetMixtures
fileGetMixtures fp = runExceptT do
  msData <- ExceptT (fRead fp)
  let eMs = readEither msData :: Either String MixturesMap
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

fileAppendMixtureUnit :: FilePath -> AppendMixtureUnit
fileAppendMixtureUnit fp mid mu = runExceptT do
  ms  <- ExceptT (fileGetMixtures fp)
  let ms' = adjust (simplify . (mu:)) mid ms
  ExceptT (writeMixtures fp ms')

writeMixtures :: FilePath -> MixturesMap -> IO (Result ())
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
     (fileAppendMixtureUnit fp)
