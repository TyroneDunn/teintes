module Teintes.Cli.Utils where

import System.Directory ( doesDirectoryExist )

teintesDir  = ".teintes/"
dataDir     = ".teintes/data/"
coloursDat  = dataDir ++ "colours.dat"
mixturesDat = dataDir ++ "mixtures.dat"
pigmentsDat = dataDir ++ "pigments.dat"

repositoryExists :: IO Bool
repositoryExists = doesDirectoryExist teintesDir
