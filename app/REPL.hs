module Main ( main ) where

import System.IO ( BufferMode( NoBuffering ), hSetBuffering, stdout )
import Teintes.ExternalDSL.Interpreter ( interpret )


-- todo - Implement REPL interface
--          options and commands, e.g. :q, :s ...
--          history
--          shutdown sequence
--          ...
          
main :: IO ()
main = do
    hSetBuffering stdout NoBuffering
    putStrLn "Teintes Intepreter, version 0.1.1"
    repl
  where
    repl = do
      putStr "λ "
      input <- getLine
      if (not . null) input
      then interpret input >> repl
      else repl
