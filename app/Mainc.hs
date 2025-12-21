module Main ( main ) where

import System.Environment ( getArgs )
import System.IO ( readFile )
import Teintes.ExternalDSL.Interpreter ( interpret )

-- TODO - Implement full CLI
main :: IO ()
main = do
  args <- getArgs
  case args of
    ["--inline", script] -> interpret script
    ["-i",       script] -> interpret script
    [srcFile]            -> do src <- readFile srcFile
                               interpret src
