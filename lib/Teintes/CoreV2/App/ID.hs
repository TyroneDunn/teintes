module Teintes.CoreV2.App.ID
    ( ID, sampleID0, sampleID1, sampleID2, sampleID3 ) where

import Teintes.CoreV2.App.Error ( Error(..) )
import Data.Either.Validation


type ID = String


sampleID0 :: ID
sampleID0 = "sample"

sampleID1 :: ID
sampleID1 = "TitaniumWhite"

sampleID2 :: ID
sampleID2 = "LeadWhite"

sampleID3 :: ID
sampleID3 = "BlueOchre"
