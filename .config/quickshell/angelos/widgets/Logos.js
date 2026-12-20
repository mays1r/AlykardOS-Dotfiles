.pragma library

// AlykardOS logos (widgets/AngelLogo.qml; Settings → Bar → Logo). ASCII bitmaps in the
// Icons.js alphabet ('#' ink, 'o' accent, 'x' accent2, 'y' gold, 'w' white, 'f' lavender,
// 'r' red) plus a few colours of their own that AngelLogo passes as a palette.

// ---- emblems: 19 wide; the first `halo` rows are the halo (horns while the demon rules) ----
const emblems = {
    heart: {
        halo: 4,
        rows: [
            "......yyyyyyy......",
            ".....y.......y.....",
            "......yyyyyyy......",
            "...................",
            "#.....##...##.....#",
            "#w#..#wo#.#oo#..#w#",
            "#ww###ooo#ooo###ww#",
            ".#www#ooooooo#www#.",
            "..#w#.#ooooo#.#w#..",
            "...##..#ooo#..##...",
            "........#o#........",
            ".........#........."
        ]
    },
    pill: {
        halo: 4,
        rows: [
            "......yyyyyyy......",
            ".....y.......y.....",
            "......yyyyyyy......",
            "...................",
            "....###########....",
            "...#wwooo#xxxxx#...",
            "..#wooooo#xxxxxx#..",
            "..#oooooo#xxxxxw#..",
            "..#oooooo#xxxxxx#..",
            "...#ooooo#xxxxx#...",
            "....###########....",
            "..................."
        ]
    },
    // no halo: the demon turns the star red instead
    star: {
        halo: 0,
        rows: [
            "...x.....#.........",
            "..xwx...#w#........",
            "...x....#y#........",
            ".......#yyy#.......",
            ".....##yyyyy##.....",
            "....#yyyywyyyy#....",
            ".....##yyyyy##.....",
            ".......#yyy#.......",
            "........#y#.....x..",
            "........#y#....xwx.",
            ".........#.......x."
        ]
    },
    cd: {
        halo: 3,
        rows: [
            "......yyyyyyy......",
            ".....y.......y.....",
            "......yyyyyyy......",
            "......#######......",
            ".....#wwxxxoo#.....",
            "....#wxxyyyooo#....",
            "....#xxy###yoo#....",
            "....#xy##.##yo#....",
            "....#xxy###yox#....",
            "....#oxxyyyxxo#....",
            ".....#ooxxxxo#.....",
            "......#######......"
        ]
    },
    // a white kitty face: pink ears, a heart nose, blush ('p')
    kitty: {
        halo: 3,
        rows: [
            "......yyyyyyy......",
            ".....y.......y.....",
            "......yyyyyyy......",
            "..#.............#..",
            "..##...........##..",
            "..#o#.........#o#..",
            "..#oo#########oo#..",
            "..#wwwwwwwwwwwww#..",
            "..#www#wwwww#www#..",
            "..#wpwwwowowwwpw#..",
            "...#wwwwwowwwww#...",
            "....###########...."
        ]
    }
};
const horns = [
    "...r...........r...",
    "...rr.........rr...",
    "....rr.......rr....",
    ".....rr.....rr....."
];

// emblem rows: the halo swapped for horns while the demon rules
function emblem(name, demon) {
    const e = emblems[name] || emblems.heart;
    if (!demon || !e.halo)
        return e.rows;
    return horns.slice(horns.length - e.halo).concat(e.rows.slice(e.halo));
}
function emblemHasHalo(name) {
    return !!(emblems[name] || emblems.heart).halo;
}

// ---- pixel wordmarks (the text ones — classic, angel — are drawn by AngelLogo) ----
// Made by scripts/wordmark-art.py from pixel fonts, on the 9 px title font's grid, so
// their letters are as tall as "angel" set in it; `scale` is the art pixel against that
// grid (hell: Jacquard 24 at half of it).
//   windose: white sticker letters, an ink outline, a coloured rim; the O is a pill
//   hell:    Jacquard 24 blackletter in red, a dark-red shadow, drips ('r' 'd' 'k' 'e')
//   chrome:  Y2K bands white → silver → grey horizon → pink ('s' 'g' 'p'), a sparkle
const wordmarks = {
    windose: {
        scale: 1,
        rows: [
            "............................................................",
            "............................................................",
            "..xxxxxxxxxxx....xxxxxx.................xxxxxxxxxxxxxxxxxxx.",
            ".xx####x####x....x####x.................x##########x######xx",
            ".x##ww###ww#xxxxxx#ww#xxxxxxxxxxxxxxxxxxx#ww##oooo###wwww##x",
            "xx#wwww##ww########ww#####################ww#owoooo#ww##ww#x",
            "x##w##w##ww#ww##ww#ww#ww##wwwww#ww#ww##wwwww#oooooo#ww#####x",
            "x#ww##ww#ww#ww##ww#wwww##ww##ww#wwww##ww##ww#########wwww##x",
            "x#wwwwww#ww##wwww##www###ww##ww#www###ww##ww#wwwwww#####ww#x",
            "x#ww##ww#ww##wwww##wwww##ww##ww#ww##x#ww##ww#wwwwww#ww##ww#x",
            "x#ww##ww#ww###ww###ww#ww##wwwww#ww#xx##wwwww##wwww###wwww##x",
            "x#############ww#x#################xxx#############x######xx",
            "xxxxxxxxxxx#www##xxxxxxxxxxxxxxxxxxx.xxxxxxxxxxxxxxxxxxxxxx.",
            "..........x#####xx..........................................",
            "..........xxxxxxx..........................................."
        ]
    },
    hell: {
        scale: 0.5,
        rows: [
            ".....................................................................................................",
            ".....................................................................................................",
            ".....................................................................................................",
            ".....................................................................................................",
            ".....................................................................................................",
            ".....................................................................................................",
            ".....kkkkkkk.kkk....kkk.............kkk.........................kkk.....kkkkkkk..kkkk....kkkkkk.kkk..",
            "....kkeeeeekkkekk..kkekk...........kkekk.......................kkekk...kkeeekekk.keekk.kkkeeeekkkekk.",
            "...kkekddrrdkkrekk.kerdk...........kerdk.......................kerdkk..kerrrerdkkkrrekkkeerrrreeerdk.",
            "..kkekdkkrreeerrekkkrrdk...........krrdk.......................krreekk.krdrrrddeeerrrekkrrddrrrrrddk.",
            "..kekdkeekrrrddrddkkrrdk...........krrdk.......................kkrrrekkkkdkdrderdddrrrdkrrdkkdrrddkk.",
            "..kkdkerrekrrdkkdkkkrrdkkkk..kkk...krrdkkkkk..kkkkkkk..kkkkkkk..kkrrrdk.kkkkrdrrdkkrrrdkrreekkkddkk..",
            "...kkekdrrdrrdkkkk.krrdkkekkkkekk..krrdeekekk.keeeeekkkkekeeekkkkerrrekk.keerdrrdkkrrrdkrrrrekkkkk...",
            "....kkdkrrdrrdk....krrdkkrekkerdkkkkrrekrerdkkkrddrrekkerekrrdkkerddrrdk.kkdrdrrdkkrrrdkrdddreekkk...",
            ".....kkkrrdrrdk....krrdkerreerreeekkrrddrrddkkerdkrrddkkrrdkddkkrrdkrrdk.keerdrrdkkrrrdkkekkkdreekk..",
            ".......krrerrdk....krrdkkdrrddrrdddkrrdkrddkkkrrdkrrdkkkrrdkkkkkrrdkrrdk.kkdrdrrdkkrrrdkkkeeekkrrekk.",
            ".....kkkrrdrrdk....krrdkkkrrdkrrdkkkrreerdkk.krrdkrrdk.krrdk...krrdkrrdk..kkrdrrdkkrrrdk.kkddekkdrdk.",
            "....kkeekddrrdk....krrdk.krrdkrrdk.krrddrdk..krrdkrrdk.krrdk...krrdkrrdk...krdrrdkkrrrdkkkkkkkeeerdk.",
            "...kkerddkkrrdkkk..krrdk.krrdkrrdk.krrdkrdk..krrdkrrdk.krrdk...krrdkrrdk...kkerddkkrdddkeeeekkkdrrdk.",
            "..kkerddkekrrdkekkkkrrdk.krrderrdkkkrrdkrdkkkkrrdkrrdkkkrrdk..kkrrdkrrdk.kkkkrddkkkrdkkkrrrrekkkrrdk.",
            "..kerreeekdrreekdkkerrekkkrrdkrrdkkerrekreekkerreerrekkerrdk..kerreerddk.keeereeeeekdkkekrrrreeerddk.",
            "..krddrrddkkrrddkkkkrdddkerreerddkkkrdddkrddkkrrrrdrrdkkrrdk..kkdrrrddkk.krdddrrrrddkkekdkddrrrdddkk.",
            "..kkdkkddkkkkddkk..kkdkkerrdddddkk.kkdkkkkdkkkkddddkddkkkddk...kkkdddkk..kkdkkkddddkkkkdkkkkkdddkkk..",
            "...kkkkkkk..kkkk....kkkkrrddkkkkk...kkk..kkk..kkkkkkkkk.kkkk.....kkkkk....kkk.kkkkkk..kkk...kkkkk....",
            ".......................krddkeeekk....................................................................",
            ".......................kkeeerrddk....................................................................",
            "........................kkdddddkk....................................................................",
            ".........................kkkkkkk.....................................................................",
            ".....................................................................................................",
            ".....................................................................................................",
            "....................................................................................................."
        ]
    },
    chrome: {
        scale: 1,
        rows: [
            "..............................................................",
            "...........................................................w..",
            "..####.####......####...................##########.######.wyw.",
            ".##ww###ww#......#ww#...................#ww##wwww###wwww##.w..",
            ".#wwww##ww########ww#####################ww#ww##ww#ww##ww#....",
            "##w##w##ww#ww##ww#ww#ww##wwwww#ww#ww##wwwww#ww##ww#ww#####....",
            "#ss##ss#ss#ss##ss#ssss##ss##ss#ssss##ss##ss#ss##ss##ssss##....",
            "#gggggg#gg##gggg##ggg###gg##gg#ggg###gg##gg#gg##gg#####gg#....",
            "#ss##ss#ss##ssss##ssss##ss##ss#ss##.#ss##ss#ss##ss#ss##ss#....",
            "#pp##pp#pp###pp###pp#pp##ppppp#pp#..##ppppp##pppp###pppp##....",
            "#############pp#.#################...#############.######.....",
            "..........#ppp##..............................................",
            "..........#####..............................................."
        ]
    }
};
function wordmark(name) {
    return wordmarks[name] ? wordmarks[name].rows : null;
}
function wordmarkScale(name) {
    return wordmarks[name] ? wordmarks[name].scale : 1;
}
