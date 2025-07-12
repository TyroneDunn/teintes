module ToneMap.Core.Mixtures.Domain.Map where

import ToneMap.Core.Mixtures.Domain.Mixture (Mixture)
import ToneMap.Core.Mixtures.Domain.Error ( mixtureNotFound, mixtureAlreadyExists )
import ToneMap.Core.App.Domain ( ID, Result, success, failure )
import Data.Map ( Map )
import qualified Data.Map as M

type MixturesMap = Map ID Mixture

lookupMixture :: ID -> MixturesMap -> Result Mixture
lookupMixture id ms =
  case M.lookup id ms of
    Nothing -> failure (mixtureNotFound id)
    Just m  -> success m 

insertMixture :: ID -> Mixture -> MixturesMap -> Result MixturesMap
insertMixture id m ms =
  case M.lookup id ms of
    Just _  -> failure (mixtureAlreadyExists id)
    Nothing -> success (M.insert id m ms)

updateMixture :: ID -> Mixture -> MixturesMap -> Result MixturesMap
updateMixture id m' ms =
  case M.lookup id ms of
    Nothing -> failure (mixtureNotFound id)
    Just m  -> success (M.update (const (Just m')) id ms)

deleteMixture :: ID -> MixturesMap -> Result MixturesMap
deleteMixture id ms =
  case M.lookup id ms of
    Nothing -> failure (mixtureNotFound id)
    Just m  -> success (M.delete id ms) 
