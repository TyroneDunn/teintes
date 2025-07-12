module ToneMap.Core.App.Init where

import ToneMap.Core.App.Language.Event ( EventL )
import ToneMap.Core.App.Language.Event.Scripts ( input, output, requestStartListening )
import System.IO ( stdin, stdout )

-- TODO - move to Event.Scripts

provideInitSequence :: EventL ()
provideInitSequence = do
  provideStdIO
  requestStartListening

provideStdIO :: EventL ()
provideStdIO = do
  output stdout
  input stdin
