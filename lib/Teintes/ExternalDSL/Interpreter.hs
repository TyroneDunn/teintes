module Teintes.ExternalDSL.Interpreter
    ( interpret ) where

import Teintes.ExternalDSL.Language ( mkAST, tokenize, translate )
import Teintes.ExternalDSL.Parser ( parse )
import Teintes.InternalDSLV2.Interpreter ( runTeintesL )

interpret :: String -> IO ()
interpret src = do
    let [(tokens, rem)] = parse tokenize src
    if not (null rem)
    then putStrLn ("Lexical analysis error...\nRemaining input: " ++ rem)
    else case mkAST tokens of
           [] -> putStrLn "Syntax analysis error"
           [(ast, trem)] ->
             if not (null trem)
             then putStrLn "Syntax analysis error"
             else runTeintesL (translate ast)
