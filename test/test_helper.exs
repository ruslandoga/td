ExUnit.start()

# Keep TDLib's native request logs out of the test output.
TD.execute(~s({"@type":"setLogVerbosityLevel","new_verbosity_level":1}))
