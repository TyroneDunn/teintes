module Teintes.Persistence.Utils where

import System.Directory ( doesDirectoryExist )

teintesDir :: FilePath
teintesDir  = ".teintes/"

dataDir :: FilePath
dataDir = ".teintes/var/"

impureTonesDat  :: FilePath
impureTonesDat = dataDir ++ "impure.dat"

pureTonesDat :: FilePath
pureTonesDat = dataDir ++ "pure.dat"

symbolsDat :: FilePath
symbolsDat = dataDir ++ "symbols.dat"

repositoryExists :: IO Bool
repositoryExists = doesDirectoryExist teintesDir
