"""Build a local Studio-only, single-session acceptance reel from the playable place."""
from pathlib import Path
import subprocess,sys,xml.etree.ElementTree as ET,shutil,tempfile
here=Path(__file__).resolve().parent
base=here.parent
place=base/'BARBREAK-Encore.rbxlx'
dest=Path(sys.argv[1]) if len(sys.argv)>1 else base/'BARBREAK-Encore-Studio-Tour.rbxlx'
assert dest.resolve()!=place.resolve() and dest.suffix=='.rbxlx'
xml=place.read_text('utf8')
def snippet(name):
    return (here/(name+'.luau')).read_text('utf-8-sig')
server=snippet('StageTour')
a=server.index('    local G=')
b=server.index('    for i=1,6 do',a)
server=server[:a]+'''    local lines={
        {"You watch reruns 24/7, even the remote needs a break!",1},
        {"Your bars buffer on stage, the replay beat you here, watch the front row rise!",4},
        {"Your cut draws a crowd, even combs laugh out loud!",3},
        {"Your sneakers smell like trouble, even the breeze went home!",3},
        {"That couch knows your name, your snacks got top billing!",5},
        {"Tokyo neon cuts the night, your live stream ducked out of sight!",5,1},
    }
'''+server[b:]
a=server.index('        local line=G.')
b=server.index('        local duration=',a)
server=server[:a]+'''        local spec=T.compile(row[1],row[2],"scheme","tour-"..i,spitter,3-spitter)
'''+server[b:]
server=server.replace('side=spitter,bonus=true','side=spitter,bonus=true,culture=row[3]')
server='''
if game:GetService("RunService"):IsStudio() then
    local ready=Instance.new("RemoteEvent")
    ready.Name="StartReel"
    local sent=false
    ready.OnServerEvent:Connect(function(player)
        if sent or #game.Players:GetPlayers()~=1 then return end
        sent=true
        task.wait(1)
'''+server+'''
        ready:FireClient(player)
    end)
    ready.Parent=shared
end
'''
client='''
if game:GetService("RunService"):IsStudio() then
    local p=game.Players.LocalPlayer
    local ch=p.Character or p.CharacterAdded:Wait()
    ch:WaitForChild("HumanoidRootPart")
    local ready=shared:WaitForChild("StartReel",25)
    assert(ready,"Tour driver missing")
    task.wait(1)
    do
'''+snippet("Listen")+'''
        local probes={}
        for _,name in {"HostBus","DeliveryPitch","CrowdBus","MusicBus","Transient"} do
            local probe=Instance.new("AudioAnalyzer")
            probe.SpectrumEnabled=false
            probe.Parent=S
            local wire=Instance.new("Wire")
            wire.SourceInstance=S:WaitForChild(name,8)
            wire.TargetInstance=probe
            wire.Parent=probe
            probes[name]=probe
        end
        data.peaks={}
        local meter=R.Heartbeat:Connect(function()
            for name,probe in probes do
                data.peaks[name]=math.max(data.peaks[name] or 0,probe.RmsLevel)
            end
        end)
        ready.OnClientEvent:Once(function()
            meter:Disconnect()
            local ok=data.lines==6 and data.hosts==12 and #data.replies==6 and #data.shots==6
                and #data.animations==data.expected and data.errors==0 and data.overlaps==0
                and not table.find(data.shots,"missing")
            for _,name in map do if not data.tracks[name] then ok=false end end
            for name,probe in probes do
                if (data.peaks[name] or 0)<=.00001 then ok=false end
                probe:Destroy()
            end
            data.result=ok and "PASS" or "CHECK"
            save()
            print("BARBREAK_TOUR",stamp.Value)
            ui:toast("Tour "..data.result.."   /   See Output for audio and shot counts")
        end)
        ready:FireServer()
    end
end
'''
for folder,ending,addition in [('server','server',server),('client','client',client)]:
    src=(base/'src'/folder/('Main.'+ending+'.luau')).read_text('utf-8-sig').strip()
    assert xml.count(src)==1
    source=src+'\n'+addition
    if shutil.which('luau-compile'):
        with tempfile.TemporaryDirectory() as tmp:
            path=Path(tmp)/'Tour.luau'
            path.write_bytes(source.encode('utf8'))
            subprocess.run(['luau-compile','--null',path],check=True)
    xml=xml.replace(src,source)
doc=ET.fromstring(xml)
assert len(list(doc.iter('ProtectedString')))>=28
dest.write_bytes(xml.encode('utf8'))
print(dest.name,"ready for a one-player Studio Play session")
