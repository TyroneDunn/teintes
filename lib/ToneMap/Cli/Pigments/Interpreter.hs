module ToneMap.Cli.Pigments.Interpreter where

import ToneMap.Cli.Runtime ( Runtime )
import ToneMap.Core.Pigments.Language.Effect ( PigmentsStoreControlL )

-- TODO - Define interpreter
runPigmentsStoreControl :: Runtime -> PigmentsStoreControlL a -> IO a
runPigmentsStoreControl = undefined


interpretPigmentsStoreControl :: Runtime -> PigmentsStoreControlL a -> IO a
interpretPigmentsStoreControl = undefined
