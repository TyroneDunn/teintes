module Teintes.InternalDSLV2.Interpreter
    ( runTeintesL ) where

import Control.Monad.Free ( foldFree )
import Teintes.InternalDSLV2.Error ( formatError )
import Teintes.InternalDSLV2.Impure.Interpreter ( runImpureToneL )
import Teintes.InternalDSLV2.Pure.Interpreter ( runPureToneL )
import Teintes.InternalDSLV2.Symbol.Interpreter ( runSymbolL )
import Teintes.InternalDSLV2.SystemLanguage ( TeintesL, TeintesF(..) )


runTeintesL :: TeintesL a -> IO a
runTeintesL = foldFree runTeintesF

runTeintesF :: TeintesF a -> IO a
runTeintesF (LogError err next) = do
    putStrLn (formatError err)
    pure (next ())

runTeintesF (EvalImpureToneL script next) = do
    result <- runImpureToneL script
    pure (next result)

runTeintesF (EvalPureToneL script next) = do
    result <- runPureToneL script
    pure (next result)

runTeintesF (EvalSymbolL script next) = do
    result <- runSymbolL script
    pure (next result)
