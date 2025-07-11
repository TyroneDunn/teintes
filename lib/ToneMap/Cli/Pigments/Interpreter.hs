module ToneMap.Cli.Pigments.Interpreter where

import ToneMap.Cli.Runtime ( Runtime )
import ToneMap.Core.Pigments.Language.Effect ( PigmentsStoreControlL )

interpretPigmentsStoreControlL :: Runtime -> PigmentsStoreControlL a -> IO a
interpretPigmentsStoreControlL runtime script
  = foldFree (interpretPigmentsStoreControlF runtime) script


interpretPigmentsStoreControlF :: Runtime -> PigmentsStoreControlL a -> IO a
interpretPigmentsStoreControlF runtime _script = undefined
