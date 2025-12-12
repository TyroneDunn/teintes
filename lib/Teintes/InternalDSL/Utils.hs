module Teintes.InternalDSL.Utils where

import System.Directory

teintesDir :: FilePath
teintesDir  = ".teintes/"

dataDir  :: FilePath
dataDir     = ".teintes/data/"

coloursDat  :: FilePath
coloursDat  = dataDir ++ "colours.dat"

mixturesDat  :: FilePath
mixturesDat = dataDir ++ "mixtures.dat"

pigmentsDat :: FilePath
pigmentsDat = dataDir ++ "pigments.dat"

repositoryExists :: IO Bool
repositoryExists = doesDirectoryExist teintesDir
