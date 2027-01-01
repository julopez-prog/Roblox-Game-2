local shared=game.ReplicatedStorage:WaitForChild("BarBreak")
require(script.Parent.Hub).build()
local remote=Instance.new("RemoteEvent")
remote.Name="Battle"
require(script.Parent.StageManager).start(remote)
remote.Parent=shared
