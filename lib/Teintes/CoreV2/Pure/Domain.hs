module Teintes.CoreV2.Pure.Domain where

data PureTone = PureTone
    { pureToneName         :: String
    , pureToneCode         :: String
    , pureToneManufacturer :: String
    , pureToneSeries       :: String
    } deriving (Eq, Show, Read)
