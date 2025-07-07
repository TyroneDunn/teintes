module ToneMap.Core.App.Init where

import ToneMap.Core.App.Language.Event
import System.IO 

init :: EventL ()
init = do
  requestNewInputSource stdin
  requestStartListening
