-- The three indices are stable. A reference, an online subject and a rhymed answer.
local C={}
local lead={
    {"Tokyo neon cuts the night","tower"},
    {"I light the Eiffel Tower bright","tower"},
    {"Newton's apple took flight","apple"},
    {"Wright brothers on my first flight","plane"},
    {"I flash like a firefly at night","star"},
    {"Great white with a beat for a bite","fin"},
    {"I turn one flashlight into daylight","star"},
    {"I ride the wind like a kite","kite"},
    {"My live stream sold out tonight","video"},
    {"I speedrun straight through the fight","game"},
    {"Everest ice in my flow","peak"},
    {"Antarctic wind when I blow","snow"},
    {"Galileo saw the stars in my show","star"},
    {"I paint starry swirls with Van Gogh","paint"},
    {"Snow leopard tracks in the snow","paw"},
    {"Flamingo pose on one toe","wing"},
    {"I pull the beat like a yo-yo","spin"},
    {"My dominoes fall in a row","dice"},
    {"My meme hit a million in a row","heart"},
    {"I moonwalk in slow-mo","rewind"},
    {"New York drums in the street","tower"},
    {"Miami bass brings the heat","sun"},
    {"Bolt speed in my feet","bolt"},
    {"Shakespeare with a drum machine beat","book"},
    {"Cheetah paws on concrete","paw"},
    {"Penguin slide on repeat","snow"},
    {"New sneakers squeak to the beat","shoe"},
    {"Pizza fresh from the heat","slice"},
    {"Flame emoji on every beat","fire"},
    {"NPCs march to my beat","game"},
    {"Big Ben chimes on time","clock"},
    {"Great Wall steps on my climb","brick"},
    {"Einstein bends space and time","atom"},
    {"Ada wrote the code for my rhyme","code"},
    {"Spider webs in half the time","web"},
    {"Even my sloth can climb","tree"},
    {"I mix lemonade with lime","lemon"},
    {"I turn a beat on a dime","coin"},
    {"My podcast drops at prime time","mic"},
    {"Even my bot can rhyme","bot"},
    {"From London with a crown","crown"},
    {"Sydney cheers from upside down","wave"},
    {"Cleopatra with the crown","crown"},
    {"Chaplin shut the whole house down","film"},
    {"Lion roar shakes the ground","paw"},
    {"Kangaroo bounce through town","spring"},
    {"I spin the carousel around","spin"},
    {"My skateboard owns this town","boardwalk"},
    {"My reaction shook the town","video"},
    {"My hashtag wears the crown","tag"},
    {"Paris lights through the rain","tower"},
    {"I caught the last London train","train"},
    {"Da Vinci blueprints in my brain","paint"},
    {"I chart like Earhart in a plane","plane"},
    {"Eight arms like an octopus in my lane","wave"},
    {"Duck feet dancing in the rain","rain"},
    {"My umbrella drums in the rain","rain"},
    {"Lyrics on a paper plane","plane"},
    {"My cloud just made it rain","cloud"},
    {"I shake off brain rot on the train","brain"},
    {"Vegas lights on my track","dice"},
    {"I took a lap through the Outback","sun"},
    {"Houdini with the comeback","star"},
    {"Jordan on a fast break attack","ball"},
    {"One wolf leads the pack","paw"},
    {"Whale song on my backing track","fin"},
    {"Bass drums in my backpack","bag"},
    {"Boomerang bars come right back","rewind"},
    {"I make a glitch sound like a track","game"},
    {"I made clickbait clap back","cursor"},
    {"Mars looks close from up here","planet"},
    {"I made the moon switch gears","moon"},
    {"Armstrong steps with no fear","moon"},
    {"Curie made the signal clear","atom"},
    {"Bat sonar in my ear","wave"},
    {"Even polar bears stand and cheer","snow"},
    {"My mirror makes the picture clear","glass"},
    {"Bass in my headphones loud and clear","headset"},
    {"My selfie broke the lens this year","camera"},
    {"My clip went viral this year","video"},
    {"Sahara heat in my hand","sun"},
    {"I stack pyramids in the sand","peak"},
    {"Tesla sparks at my command","bolt"},
    {"Beethoven with a marching band","keys"},
    {"Elephant steps shake the land","paw"},
    {"Crab walk across the sand","wave"},
    {"I stretch a beat like a rubber band","spring"},
    {"My hourglass ran out of sand","clock"},
    {"One mouse click commands the band","cursor"},
    {"I built a Roblox stage by hand","brick"},
    {"Mexico City hears the sound","wave"},
    {"Fuji clouds touch the ground","peak"},
    {"Archimedes turned the world around","spin"},
    {"Buzz left prints on lunar ground","moon"},
    {"Capybara calm when the bass comes round","wave"},
    {"Falcon dive to the ground","wing"},
    {"My basketball spins around","ball"},
    {"My vinyl shakes the ground","disc"},
    {"Final boss on the last round","game"},
    {"Full Wi-Fi bars all around","wifi"},
}
local subjects={
    {"your live stream","your clip","your feed","your highlight reel","your camera","your selfie","your speedrun","your upload","your thumbnail","your replay"},
    {"your Wi-Fi","your meme","your group chat","your stream","your side quest","your slow-mo edit","your loading bar","your channel","your hot take","your screen"},
    {"your combo","your streak","your emote","your dance clip","your speedrun","your avatar","your replay","your ranked squad","your flex","your win screen"},
    {"your algorithm","your podcast","your reboot","your code","your edit","your remix","your chatbot","your autocorrect","your hot take","your ping"},
    {"your fan club","your comment section","your trend","your feed","your squad","your highlight reel","your dance loop","your emoji","your meme page","your crown filter"},
    {"your server","your signal","your download","your playlist","your brain rot","your bot","your group chat","your save file","your nav app","your search bar"},
    {"your glitch","your game plan","your backpack skin","your clickbait","your comeback clip","your voice chat","your chat log","your reaction","your trophy case","your loot drop"},
    {"your selfie stick","your voice note","your notification","your ringtone","your clip","your webcam","your viral post","your stream","your remix","your headphone jack"},
    {"your mouse click","your game pad","your tutorial","your obby","your low-poly build","your scoreboard","your group chat","your keyboard","your boss fight","your stream"},
    {"your Wi-Fi","your final boss","your demo","your sound check","your emote","your comment thread","your profile pic","your livestream","your mic check","your chat"},
}
local closers={
    {"ducked out of sight","asked for a night-light","missed the last flight","lost a staring fight","needs a rewrite","called it a night","still can't spell right","forgot to turn bright","froze in the spotlight","just ran a red light"},
    {"missed the whole show","loaded way too slow","got buried in snow","gave my verse a follow","hit a new low","has nowhere to go","took a bow in slow-mo","just lost to my echo","went missing in the front row","showed up two beats ago"},
    {"couldn't find a seat","asked for a receipt","can't handle the heat","took a nap on the beat","ran off down the street","just pressed delete","surrendered to a tweet","went down in defeat","tripped on repeat","came last at the meet"},
    {"ran out of time","sold for a dime","got fined for bad rhyme","can't finish the climb","showed up past bedtime","just missed its prime","lost to a mime","went silent at showtime","clocked out at halftime","keeps buffering at runtime"},
    {"just lost the crown","got laughed out of town","fell up then fell down","plays upside down","turned the volume down","called in a clown","face-planted downtown","hit snooze at sundown","took the long way down","just shut itself down"},
    {"got stuck in the rain","missed the last train","took the slow lane","needs a new brain","lost signal again","can't handle the strain","turned into a weather vane","washed down the drain","said please explain","hit replay in vain"},
    {"lost the beat on playback","got lost in the pack","went home for a snack","fell off the track","still runs on a rack","can't handle the bass attack","just faded to black","missed the comeback","needs a new soundtrack","took a year to clap back"},
    {"won't come near","just disappeared","switched to low gear","needs a volunteer","packed up last year","shed a tiny tear","bought a souvenir","lost to a single cheer","forgot why it's here","said the coast isn't clear"},
    {"got lost in the sand","can't even land","needs a helping hand","can't follow the band","left the whole show unplanned","lost to a one-man band","went off brand","failed to understand","can't keep up with demand","folded like a deck in my hand"},
    {"lost the whole round","still hasn't found the sound","fell flat on the ground","got turned around","never made it downtown","got lost and found","can't leave the ground","went quiet when the bass came round","made a mess of surround sound","just left without a sound"},
}

function C.line(id,kind)
    assert(id%1==0 and id>=1 and id<=10000)
    local slot=math.floor((id-1)/100)+1
    local theme=math.floor((slot-1)/10)+1
    local category=math.floor((slot-1)%10/2)+1
    local target=subjects[theme][math.floor((id-1)%100/10)+1]
    local ending=closers[theme][(id-1)%10+1]
    local text=lead[slot][1]..", "..target.." "..ending.."!"
    return {text=text,topic=7,sub=category,kind=kind,tier=math.clamp(math.ceil(kind/2)+1,2,5),
        culture=id,prop=lead[slot][2]}
end
function C.draw(category,kind)
    local rows={}
    local first=math.random(10)-1
    local order=math.random(2)==1 and 3 or 7
    for i=1,6 do
        local g=(first+(i-1)*order)%10
        local cat=if category==6 then (g%5)+1 else category
        local slot=g*10+(cat-1)*2+math.random(0,1)
        rows[i]=C.line(slot*100+math.random(100),kind)
    end
    return rows
end
return C
