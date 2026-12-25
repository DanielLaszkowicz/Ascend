// Jedenaście niezależnych stanów demonstracyjnych. Żaden nie zmienia danych aplikacji.
const dayData=[
 ['Pierwszy start','Wybierz cel','kariera-strategia',null,[],['Rozmowa z klientem','Styl na co dzień','Forma i regeneracja']],
 ['Poranek','Dopytaj o szczegół','kariera-kawa',0,3,['Przeczytaj przykład|5 min','Sprawdź jedną potrzebę|10 min','Podsumuj próbę|3 min']],
 ['Dzień pracy','Jedno pytanie','kariera-dialog',1,3,['Rozgrzewka głosu|✓ Gotowe','Zapytaj o priorytet|5 min','Zapisz reakcję|3 min']],
 ['Dzień wolny','Czas na praktykę','kariera-ksiazki',0,2,['Wróć do rozdziału|15 min','Napisz własny przykład|15 min']],
 ['Mało czasu','Tylko parafraza','kariera-stoper',1,4,['Jedno zdanie|5 min','Pozostałe zadania|2 ukryte']],
 ['Intensywny dzień','Ustal kolejność','kariera-budzik',0,3,['Rozmowa|14.00','Spotkanie|14.00','Spisz wnioski|16.00']],
 ['Pusty plan','Nic na dziś','kariera-notatnik',null,0,['Dodaj z rutyn|›','Przejrzyj kursy|›']],
 ['W trakcie','Wróć do rozmowy','kariera-headset',1,3,['Rozgrzewka|✓ Gotowe','Zapytaj o priorytet|5 min','Zapisz reakcję|3 min']],
 ['Ukończone','Plan wykonany','kariera-strategia',3,3,['Rozgrzewka|✓ Gotowe','Rozmowa|✓ Gotowe','Notatka|✓ Gotowe']],
 ['Po przerwie','Zacznij spokojnie','kariera-kawa',null,0,['Ostatnia lekcja|5 min','Przejrzyj zaległe|Później']],
 ['Wieczór','Co zadziałało?','kariera-lampa',2,3,['Rozgrzewka|✓ Gotowe','Rozmowa|✓ Gotowe','Krótka refleksja|3 min']]
]
function dayFrame(raw,i){
 const [state,headline,img,done,total,rows]=dayData[i], [,why,action]=raw.split('|')
 const caption=done===null?(i===0?'Od czego zacząć?':i===6?'Propozycje':'Wracaj we własnym tempie'):'Plan dnia　·　'+done+' z '+total
 return '<article class="C daily"><header><small>PIĄTEK　/　12 MARCA</small><span>△</span></header><h1>Dzisiaj</h1><div class="week">'+['Pn','Wt','Śr','Cz','Pt','So','Nd'].map((a,j)=>'<button class="'+(j===4?'on':'')+'"><span>'+a+'</span>'+(j+8)+'</button>').join('')+'</div><section>'+art(img)+'<small>'+state.toUpperCase()+'</small><h2>'+headline+'</h2><p>'+why+'</p></section><summary>'+caption+'</summary>'+(done===null?'':'<progress max="'+total+'" value="'+done+'"></progress>')+rows.map(row=>'<div class="row">'+row.split('|')[0]+'<span>'+(row.split('|')[1]||'›')+'</span></div>').join('')+'<button class="cta">'+action+'　→</button><nav>'+tabs.map((t,j)=>'<button class="'+(j===0?'on':'')+'"><i>'+icons[j]+'</i>'+t+'</button>').join('')+'</nav></article>'
}
