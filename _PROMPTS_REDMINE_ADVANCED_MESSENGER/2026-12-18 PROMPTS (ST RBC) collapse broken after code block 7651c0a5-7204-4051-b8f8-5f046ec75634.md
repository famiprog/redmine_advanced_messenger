> I see this bug: IMAGE
>
> text of note:
>
> <pasted_content id="d873">  
> {{answer(#note-31, 1/)}} Se poate sa ii dam fara server deploy. Am pus return 0 aici unde aveam probleme: #43888#note-10 si vad ca server-ul nu se plange ca primeste si asta.
>
> Am build-uit v993.0401 (nefiind v oficiala cu toate functionalitatile de le arataram).
>
> {{questions
>
> 1/ Ok sa fac push la asta pe device-uri + acest config pt gnss:
>
> ```  
> {  
>     periodSec: 15,  
>     deltaDeg: 15,  
>     minDistM: 3,  
>     maxHdop: 3,  
>     movingSpeedKmh: 5,  
>     stoppedSpeedKmh: 2,  
>     straightDistM: 100  
> }  
> ```
>
> }}
>
> La mine daca puneam orice hdop nu se mai trimiteau pozitii din cauza ca nu am semnal GPS.  
> </pasted_content id="d873">
>
> why does the collapse code break? leaving that phrase at the end?

> yes; also update CHANGELOG.md
