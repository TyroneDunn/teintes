module ToneMap.Core.App.Init where

import ToneMap.Core.App.Language.Event ( EventL, requestNewInputSource, requestStartListening )
import System.IO ( stdin )

init :: EventL ()
init = do
  requestNewInputSource stdin
  requestStartListening
