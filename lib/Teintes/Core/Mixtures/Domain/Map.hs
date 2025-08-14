module Teintes.Core.Mixtures.Domain.Map where

import Teintes.Core.App.Domain ( ID, Result, success, failure )
import Teintes.Core.Mixtures.Domain.Mixture ( Mixture )
import Teintes.Core.Mixtures.Domain.Error ( mixtureNotFound, mixtureAlreadyExists )
import Data.Map ( Map )
import qualified Data.Map as M

type MixturesMap = Map ID Mixture

lookupMixture :: ID -> MixturesMap -> Result Mixture
lookupMixture mid ms =
  case M.lookup mid ms of
    Nothing -> failure (mixtureNotFound mid)
    Just m  -> success m 

insertMixture :: ID -> Mixture -> MixturesMap -> Result MixturesMap
insertMixture mid m ms =
  case M.lookup mid ms of
    Just _  -> failure (mixtureAlreadyExists mid)
    Nothing -> success (M.insert mid m ms)

updateMixture :: ID -> Mixture -> MixturesMap -> Result MixturesMap
updateMixture mid m' ms =
  case M.lookup mid ms of
    Nothing -> failure (mixtureNotFound mid)
    Just _  -> success (M.update (const (Just m')) mid ms)

deleteMixture :: ID -> MixturesMap -> Result MixturesMap
deleteMixture mid ms =
  case M.lookup mid ms of
    Nothing -> failure (mixtureNotFound mid)
    Just _  -> success (M.delete mid ms) 
