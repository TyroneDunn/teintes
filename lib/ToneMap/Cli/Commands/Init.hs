module ToneMap.Cli.Commands.Init ( initialiseRepository ) where

import System.Directory ( createDirectory, doesDirectoryExist )
import System.IO ( writeFile )

teintesDir = ".teintes/"
dataDir    = ".teintes/data/"

initialiseRepository :: IO ()
initialiseRepository = do
  exists <- doesDirectoryExist teintesDir
  if not exists
    then createTeintesRepository
    else showRepositoryAlreadyExistsError

createTeintesRepository :: IO ()
createTeintesRepository = do
  createDirectory teintesDir
  createDirectory dataDir
  writeFile (dataDir ++ "colours.dat")  e
  writeFile (dataDir ++ "mixtures.dat") e
  writeFile (dataDir ++ "pigments.dat") e
  putStrLn "Teintes repository initialised"
    where
      e = show (M.empty :: Map Int Int)

showRepositoryAlreadyExistsError :: IO ()
showRepositoryAlreadyExistsError = putStrLn "[Error] - Repository already exists"
