module ToneMap.Interpreter.Pigments.Interpreter where

import ToneMap.Interpreter.Runtime ( Runtime )
import ToneMap.Core.Pigments.Language.Effect ( PigmentsStoreControlL )

-- TODO - Define interpreter
runPigmentsStoreControl :: Runtime -> PigmentsStoreControlL a -> IO a
runPigmentsStoreControl = undefined


interpretPigmentsStoreControl :: Runtime -> PigmentsStoreControlL a -> IO a
interpretPigmentsStoreControl = undefined
