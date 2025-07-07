module ToneMap.Core.App.Init where

import ToneMap.Core.App.Language.Event
  ( EventL, input, output, requestStartListening )
import System.IO ( stdin, stdout )

initialiseApp :: EventL ()
initialiseApp = do
  output stdout
  input stdin
  requestStartListening
