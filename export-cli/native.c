#include <stdlib.h>
#include <string.h>
#include <assert.h>
#include <ctype.h>
#include "../matte/src/matte.h"
#include "../matte/src/matte_vm.h"
#include "../matte/src/matte_store.h"
#include "../matte/src/matte_string.h"
#include "../matte/src/matte_array.h"
#include "../matte/src/matte_mvt2.h"

#define SETTINGS_MASK 0x110000
#define IS_WALLED_MASK 0x010000
#define IS_OBSCURED_MASK 0x100000



#define CHECK_ARG(__V__, __T__) if(matte_value_type(__V__) != __T__) assert(!"Incorrect parameter value.");




#define wyvern_gate__native__bfs__q_push(__v__) (matte_array_push(q, __v__))


uint64_t WYVERN_GATE__NATIVE__BFS__BAD_ID() {
    uint64_t data = 0;
    ((int*)&data)[0] = -(0xffffffff/2);
    ((int*)&data)[1] = -(0xffffffff/2);
    return data;
}

#define WYVERN_GATE__NATIVE__BFS__TOO_BIG 4096


static uint64_t wyvern_gate__native__bfs__xy_to_id(int x, int y) {
    uint64_t data = 0;
    ((int*)&data)[0] = x;
    ((int*)&data)[1] = y;
    return data;
}

static uint64_t wyvern_gate__native__bfs__id_to_x(uint64_t id) {
    return ((int*)&id)[0];
}
static uint64_t wyvern_gate__native__bfs__id_to_y(uint64_t id) {
    return ((int*)&id)[1];
}






#ifdef WYVERN_NCURSES
#include <ncurses.h>
#include <locale.h>
WINDOW * nc = NULL;
#endif


// directory processing
#ifdef __WIN32__
#include <windows.h>
#else
#include <dirent.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/stat.h>
#endif


// represents the external map
typedef struct {
    
    // scenery of the map, always width * height size
    matteValue_t scenery;
    
    // reference to the store
    matteStore_t * store;
    
    matte_t * matte;
} wyvern_gate__native__bfs__map_t;



static uint64_t wyvern_gate__native__bfs__new_node(int x, int y, wyvern_gate__native__bfs__map_t map) {
    uint64_t id = wyvern_gate__native__bfs__xy_to_id(x, y);
    //matteValue_t * atScenery = matte_value_object_array_at_unsafe(map.store, map.scenery, id);
    matteValue_t xV = matte_store_new_value(map.store);
    matteValue_t yV = matte_store_new_value(map.store);
    
    matte_value_into_number(map.store, &xV, x); 
    matte_value_into_number(map.store, &yV, y); 
    matteValue_t atScenery = matte_call(
        map.matte,
        map.scenery,
        "x", xV,
        "y", yV,
        NULL
    );
    
    
    uint32_t atSceneryValue = (uint32_t)matte_value_as_number(map.store, atScenery);
    if (!(atSceneryValue & IS_WALLED_MASK)) return id;
    return WYVERN_GATE__NATIVE__BFS__BAD_ID();
}



static int wyvern_gate__native__bfs__get_neighbors(
    uint64_t current,
    uint64_t * neighbors,
    wyvern_gate__native__bfs__map_t map,
    int * pattern,
    int patternSize
) {



    int neighborCount = 0;
    int x = wyvern_gate__native__bfs__id_to_x(current);
    int y = wyvern_gate__native__bfs__id_to_y(current);
    
    uint64_t i;
    int n;
    for(n = 0; n < patternSize; ++n) {
        
        i = wyvern_gate__native__bfs__new_node(
            x + pattern[n*2+0],
            y + pattern[n*2+1],
            map
        );
        
        if (i != WYVERN_GATE__NATIVE__BFS__BAD_ID())
            neighbors[neighborCount++] = i;
    }
    
    return neighborCount;
}

static uint64_t * wyvern_gate__native__bfs__get_visited(matteMVT2_t * visited, uint64_t w) {
    matteValue_t v = {};
    v.data = w;
    matteValue_t * out = matte_mvt2_find(visited, v);
    if (out == NULL) return NULL;
    return &out->data;  
  
}
static void wyvern_gate__native__bfs__set_visited(matteMVT2_t * visited, uint64_t w, uint64_t v) {
    matteValue_t wv = {};
    wv.data = v;

    matteValue_t ww = {};
    ww.data = w;

    matte_mvt2_insert(visited, ww, wv);
}


/*
    6 arguments:
        0 -> "scenery" (OBJECT), function taking an x and a y to get the scenery
        1 -> "startX" (NUMBER), x of start
        2 -> "startY" (NUMBER), y of start
        3 -> "goalX" (NUMBER), x of goal
        4 -> "goalY" (NUMBER), y of goal
        5 -> "corners" (BOOLEAN), false if no diagnal movement
*/
static matteValue_t wyvern_gate__native__bfs(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    matteStore_t * store = matte_vm_get_store(vm);

    // Preflight checks in case a mod got ahold of the BFS and is 
    // trying to be silly.
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_OBJECT);
    CHECK_ARG(args[1], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[2], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[3], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[4], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[5], MATTE_VALUE_TYPE_BOOLEAN);
    


    static int patternCorner[] = {
        1, 1,
        1, -1,
        -1, 1,
        -1, -1,
        
        -1, 0,
        1, 0,
        0, 1,
        0, -1
    };

    static int patternNoCorner[] = {
        -1, 0,
        1, 0,
        0, 1,
        0, -1
    };


    int * pattern = NULL;
    int patternSize = 0;

    if (matte_value_as_boolean(store, args[5])) {
        pattern = patternCorner;
        patternSize = 8;
    } else {
        pattern = patternNoCorner;
        patternSize = 4;
    }
    
    
    
    


    wyvern_gate__native__bfs__map_t map;
    map.scenery = args[0];
    map.store = store;
    map.matte = userData;



    uint64_t start = wyvern_gate__native__bfs__xy_to_id(
        matte_value_as_number(store, args[1]),
        matte_value_as_number(store, args[2])
    );
    uint64_t goal = wyvern_gate__native__bfs__xy_to_id(
        matte_value_as_number(store, args[3]),
        matte_value_as_number(store, args[4])
    );

    matteValue_t out = matte_store_new_value(store);
    

    // already done. no path
    if (start == goal) return out;    

    matteArray_t * q = matte_array_create(sizeof(uint64_t));
    matteMVT2_t * visited = matte_mvt2_create();
    int qIter = 0;

    uint64_t neighbors[8];
    int neighborCount;
    
    wyvern_gate__native__bfs__set_visited(visited, start, start);
    wyvern_gate__native__bfs__q_push(start);
    
    while(qIter < matte_array_get_size(q)) {
        if (qIter > WYVERN_GATE__NATIVE__BFS__TOO_BIG) {
            matte_array_remove_n(q, 0, WYVERN_GATE__NATIVE__BFS__TOO_BIG);
            qIter -= WYVERN_GATE__NATIVE__BFS__TOO_BIG;
        }

        uint64_t v = matte_array_at(q, uint64_t, qIter);
        qIter++;
        
        
        // Success! Build the path based on parent history.
        if (v == goal) {
            
            uint64_t a = v;
            uint64_t last;
            matteArray_t * returnOut = matte_array_create(sizeof(matteValue_t));
            for(;;) {
                matteValue_t xValue = matte_store_new_value(store);
                matte_value_into_number(store, &xValue, wyvern_gate__native__bfs__id_to_x(a));
                matte_array_push(returnOut, xValue);

                matteValue_t yValue = matte_store_new_value(store);
                matte_value_into_number(store, &yValue, wyvern_gate__native__bfs__id_to_y(a));
                matte_array_push(returnOut, yValue);

                
                if (*wyvern_gate__native__bfs__get_visited(visited, a) == start) {
                    matte_value_into_new_object_array_ref(store, &out, returnOut);
                    matte_array_destroy(returnOut);
                    goto L_DONE;
                }                    
                
                a = *wyvern_gate__native__bfs__get_visited(visited, a);
            }
        }
        
        neighborCount = wyvern_gate__native__bfs__get_neighbors(
            v,
            neighbors,
            map,
            pattern,
            patternSize
        );
        
        int i;
        for(i = 0; i < neighborCount; ++i) {
            uint64_t w = neighbors[i];
            // this will exclude 0,0 and is a bug, by the way.
            
            if (wyvern_gate__native__bfs__get_visited(visited, w)) continue;
            wyvern_gate__native__bfs__set_visited(visited, w, v);
            wyvern_gate__native__bfs__q_push(w);
        }
    }
L_DONE:
    // no path
    matte_mvt2_destroy(visited);
    matte_array_destroy(q);
    return out;
}

#include <stdio.h>

#ifdef __WIN32__
#include <windows.h>
#include <conio.h>
#include <ctype.h>
static char getch_unbuffered() {
    char c = 0;
    if (_kbhit())
        c = _getch();  
    return c;
}
#else
#include <signal.h>
#include <termios.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/time.h>

static struct termios term0 = {};
static int retrievedTerm = 0;

char * wyvern_gate_get_debug_stdin(matte_t * m) {
    struct termios termN = {};
    if (retrievedTerm) {
        tcgetattr(0, &termN);
        tcsetattr(0, TCSANOW, &term0);
    }

    printf("wyvgate> ");
    char * line = (char*)matte_allocate(256+1);;
    fgets(line, 256, stdin);

    if (retrievedTerm) {
        tcsetattr(0, TCSANOW, &termN);
    }
    return line;
}

static void getch_cleanup() {
  puts("\x1b");
  puts("c");
  if (retrievedTerm) {
      tcsetattr(0, TCSANOW, &term0);        
  }
}

static void getch_cleanup_and_exit(int nu) { 
  getch_cleanup();
  exit(1);
}

static char getch_unbuffered(matte_t * m) {
    if (!retrievedTerm) {
        if (!tcgetattr(0, &term0)) {
            if (matte_debugging_is_enabled(m) == 0) {
                // turn off cursor
                puts("\x1b");
                puts("[?25l");
            }
            struct sigaction handler = {};
            handler.sa_handler = getch_cleanup_and_exit;
            retrievedTerm = 1;
            struct termios termN = term0;
            termN.c_lflag &= ~ICANON;
            
            // prevents typed characters / special characters from appearing
            termN.c_lflag &= ~ECHO;
            termN.c_cc[VMIN] = 0;
            termN.c_cc[VTIME] = 0;
            
            tcsetattr(0, TCSANOW, &termN);


            sigaction(SIGABRT, &handler, NULL);
            sigaction(SIGSEGV, &handler, NULL);
            sigaction(SIGKILL, &handler, NULL);
            sigaction(SIGINT,  &handler, NULL);
            sigaction(SIGILL,  &handler, NULL);
            
            atexit(getch_cleanup);
        }
        
    }
    
    
    if (retrievedTerm) {
        setvbuf(stdin, NULL, _IONBF, 0);    
    }
    char cstr[2] = {};
    cstr[1] = 0;
    read(0, &cstr[0], 1);

    if (retrievedTerm) {
        setvbuf(stdin, NULL, _IOLBF, BUFSIZ);
    }    
    return cstr[0];
}
#endif


#ifdef __WIN32__
static void sleep_a_little(int w) {
    HANDLE timer; 
    LARGE_INTEGER ft; 

    ft.QuadPart = -(w*1000*10); // Convert to 100 nanosecond interval, negative value indicates relative time
    timer = CreateWaitableTimer(NULL, TRUE, NULL); 
    SetWaitableTimer(timer, &ft, 0, NULL, NULL, 0); 
    WaitForSingleObject(timer, INFINITE); 
    CloseHandle(timer); 
}

static const char * get_canonical_cwd() {
    #define MAX_STR_LEN 1024
    static char * path = NULL;
    if (path == NULL) {
        path = malloc(MAX_STR_LEN+1);
        GetCurrentDirectory(MAX_STR_LEN, path);
    }
    return path;
}

#define DIR_SEPARATOR '\\'




#else 







static void sleep_a_little(int w) {
    usleep(1000*w);
}

static const char * get_canonical_cwd() {
    #define MAX_STR_LEN 1024
    static char * path = NULL;
    if (path == NULL) {
        path = malloc(MAX_STR_LEN+1);
        getcwd(path, MAX_STR_LEN);
    }
    return path;
}
#endif


static matteValue_t wyvern_gate__native__getchWait(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    int waitPlease = 0;
    char c[2] = {};
    matte_t * m = userData;
    matteStore_t * store = matte_vm_get_store(vm);
    
    if (matte_value_type(args[0]) == MATTE_VALUE_TYPE_BOOLEAN) {
        waitPlease = matte_value_as_boolean(store, args[0]);
    }


    if (waitPlease) {
        while(c[0] == 0) {
            c[0] = getch_unbuffered(m);
            if (c[0] != 0) break;
            sleep_a_little(30);
        }
    } else {
      c[0] = getch_unbuffered(m);
    }
    
    matteValue_t v = matte_store_new_value(store);
    matte_value_into_string(store, &v, MATTE_VM_STR_CAST(vm, c));

    return v;
}

#define DIR_SEPARATOR '/'



static matteString_t * wyvern_gate__native__get_clean_path(matteVM_t * vm, const matteString_t * name) {
    char * str = strdup(matte_string_get_c_str(name));
    {
        char * iter = str;
        while(*iter) {
            *iter = tolower(*iter);
            iter++;
        }
    }
    if (
        strstr(str, "..") ||
        strstr(str, "/") ||
        strstr(str, "\\") ||
        strstr(str, ".exe") ||
        strstr(str, ".bat") ||
        strstr(str, ".sh") ||
        strstr(str, ".msi") ||
        strstr(str, ".dmg") ||
        strstr(str, ".apk")
    ) {
        assert(!"Illegal file name.");
        free(str);
        return NULL;
    }
    free(str);
  
    return matte_string_create_from_c_str(
        "%s%c%s%c%s",
        get_canonical_cwd(),
        DIR_SEPARATOR,
        "userdata",
        DIR_SEPARATOR,
        matte_string_get_c_str(name)
    );

}



static matteValue_t wyvern_gate__native__writeDataText(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    matteStore_t * store = matte_vm_get_store(vm);

    CHECK_ARG(args[0], MATTE_VALUE_TYPE_STRING);
    CHECK_ARG(args[1], MATTE_VALUE_TYPE_STRING);

    const matteString_t * name = matte_value_string_get_string_unsafe(store, args[0]);
    matteString_t * path = wyvern_gate__native__get_clean_path(vm, name);
    if (path != NULL) {
        const char * str = matte_string_get_c_str(matte_value_string_get_string_unsafe(store, args[1]));
        if (!strcmp(str, "")) {
            remove(matte_string_get_c_str(path));
        } else {
            FILE * f = fopen(matte_string_get_c_str(path), "wb");
            if (f == NULL) {
                matteString_t * msg = matte_string_create_from_c_str("Could not save text data to %s\n", matte_string_get_c_str(path));
                matte_vm_raise_error_string(vm, msg);
                matte_string_destroy(msg);
                matte_string_destroy(path);
                return matte_store_new_value(store);
            }
            fprintf(f, "%s", str);
            fclose(f);
        }
        matte_string_destroy(path);
    }
    return matte_store_new_value(store);
    
    
}



static matteValue_t wyvern_gate__native__readDataText(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    matteStore_t * store = matte_vm_get_store(vm);

    CHECK_ARG(args[0], MATTE_VALUE_TYPE_STRING);

    const matteString_t * name = matte_value_string_get_string_unsafe(store, args[0]);
    matteString_t * path = wyvern_gate__native__get_clean_path(vm, name);
    if (path == NULL) {
        matteString_t * str = matte_string_create_from_c_str("%s", "");
        matteValue_t v = matte_store_new_value(store);
        matte_value_into_string(store, &v, str);
        matte_string_destroy(str);
        return v;
    }
    
    
    FILE * f = fopen(matte_string_get_c_str(path), "rb");
    if (f == NULL) {
        matteString_t * str = matte_string_create_from_c_str("%s", "");
        matteValue_t v = matte_store_new_value(store);
        matte_value_into_string(store, &v, str);
        matte_string_destroy(str);
        return v;
    }
    matte_string_destroy(path);
    matteArray_t * arr = matte_array_create(1);
    char * b = malloc(4096);
    uint32_t count;
    while((count = fread(b, 1, 4096, f))) {
        matte_array_push_n(arr, b, count);
    }
    fclose(f);
    char end = 0;
    matte_array_push(arr, end);
    free(b);
    
    matteString_t * str = matte_string_create_from_c_str("%s", arr->data);
    matte_array_destroy(arr);
    matteValue_t v = matte_store_new_value(store);
    matte_value_into_string(store, &v, str);
    matte_string_destroy(str);
    return v;
}



static matteValue_t wyvern_gate__native__listDataText(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    matteStore_t * store = matte_vm_get_store(vm);
    matteArray_t * linesOut = matte_array_create(sizeof(matteValue_t));
    uint32_t i;


    #ifdef __WIN32__
        matteString_t * path = matte_string_create_from_c_str(
            "%s%c%s%c%s",
            get_canonical_cwd(),
            DIR_SEPARATOR,
            "userdata",
            DIR_SEPARATOR,
            "*"
        );

        WIN32_FIND_DATAA sinfo = {};
        HANDLE * d = (HANDLE*)FindFirstFileA(matte_string_get_c_str(path), &sinfo);
        if (d) {
            while ((FindNextFile(d, &sinfo))) {
                if (sinfo.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) continue;
                matteValue_t line = matte_store_new_value(store);
                matteString_t * file = matte_string_create_from_c_str("%s", sinfo.cFileName);
                matte_value_into_string(store, &line, file);
                matte_array_push(linesOut, line);
                matte_string_destroy(file);
            }
            FindClose(d);
        }
    #else 
        matteString_t * path = matte_string_create_from_c_str(
            "%s%c%s%c",
            get_canonical_cwd(),
            DIR_SEPARATOR,
            "userdata",
            DIR_SEPARATOR
        );

        struct stat sinfo;
        DIR * d = opendir(matte_string_get_c_str(path));
        if (d) {
            struct dirent * dent;
            while ((dent = readdir(d))) {
                matteString_t * fullPath = matte_string_create_from_c_str("%s%s", matte_string_get_c_str(path), dent->d_name);
                if (!stat(matte_string_get_c_str(fullPath), &sinfo) && S_ISREG(sinfo.st_mode)) {
                    matteValue_t line = matte_store_new_value(store);
                    matteString_t * file = matte_string_create_from_c_str("%s", dent->d_name);
                    matte_value_into_string(store, &line, file);
                    matte_array_push(linesOut, line);
                    matte_string_destroy(file);
                }
                matte_string_destroy(fullPath);
            }
            closedir(d);
        }
    #endif
    matte_string_destroy(path);

    matteValue_t linesOutV = matte_store_new_value(store);
    matte_value_into_new_object_array_ref(store, &linesOutV, linesOut);
    uint32_t len = matte_array_get_size(linesOut);
    for(i = 0; i < len; ++i) {
        matte_store_recycle(store, matte_array_at(linesOut, matteValue_t, i));
    }
    matte_array_destroy(linesOut);

    return linesOutV;
}




static uint32_t CHAR__CORNER_TOPLEFT  = 0x2552;//'╒';
static uint32_t CHAR__CORNER_TOPRIGHT = 0x2555;//'╕';
static uint32_t CHAR__CORNER_BOTTOMRIGHT = 0x2518;//'┘';
static uint32_t CHAR__CORNER_BOTTOMLEFT = 0x2514;//'└';
static uint32_t CHAR__SIDE = 0x2502;//'│';
static uint32_t CHAR__TOP = 0x2550;//'═';
static uint32_t CHAR__BOTTOM = 0x2500;//'─';

#define EFFECT_FINISHED -1

typedef struct {
    matteValue_t self;
    matte_t * m;

    int penx;
    int peny;
    
    int width;
    int height;
    
    int freeze;
    
    uint32_t * canvas;
    matteArray_t * frames; // full of uint32_t * canvas
    matteArray_t * frames_id; // full of uint32_t ids
    
    uint32_t * noFrame;
    uint32_t * currentFrame;
    matteArray_t * currentSet; // full of uint32_t ids
    
    uint32_t idStatePool;
    matteArray_t * idStatePool_dead;
    matteValue_t onCommit;
    
    matteArray_t * effects;
    matteValue_t colorHints;

} WyvGateCanvas;

static void composite(WyvGateCanvas * cr) {
    uint32_t i;
     int32_t n;

    uint32_t * currentSetFound[cr->currentSet->size];
    for(n = 0; n < cr->currentSet->size; ++n) {
        currentSetFound[n] = NULL;
        uint32_t id = matte_array_at(cr->currentSet, uint32_t, n);
        for(i = 0; i < cr->frames_id->size; ++i) {
            if (id == matte_array_at(cr->frames_id, uint32_t, i)) {
                currentSetFound[n] = matte_array_at(cr->frames, uint32_t *, i);
                break;
            }
        }
    }

    
    // painter's!
    uint32_t len = cr->width * cr->height;
    for(i = 0; i < len; ++i) {
        for(n = ((int32_t)cr->currentSet->size)-1; n >= 0; --n) {
            uint32_t * set = currentSetFound[n];
            if (set && set[i] != 0) {
                cr->canvas[i] = set[i];
                goto L_NEXT;
            }
        }
    
        cr->canvas[i] = ' ';
      L_NEXT:;
    }
}

static matteValue_t wyvern_gate__native__canvas__freeze(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    matteStore_t * store = matte_vm_get_store(vm);
    WyvGateCanvas * cr = (WyvGateCanvas*)userData;
    cr->freeze += 1;    
    return matte_store_new_value(store);
}

static matteValue_t wyvern_gate__native__canvas__thaw(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    matteStore_t * store = matte_vm_get_store(vm);
    WyvGateCanvas * cr = (WyvGateCanvas*)userData;
    cr->freeze -= 1;
    if (cr->freeze < 0) 
      cr->freeze = 0;
          
    return matte_store_new_value(store);
}


static matteValue_t wyvern_gate__native__canvas__reset(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    WyvGateCanvas * cr = (WyvGateCanvas*)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    uint32_t i;
    for(i = 0; i < cr->frames->size; ++i) {
        char * state = matte_array_at(cr->frames, char *, i);
        free(state);
    }
    matte_array_set_size(cr->frames, 0);
    matte_array_set_size(cr->frames_id, 0);
    cr->idStatePool = 0;
    matte_array_set_size(cr->idStatePool_dead, 0);
    
    return matte_store_new_value(store);
}


static matteValue_t wyvern_gate__native__canvas__resize(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[1], MATTE_VALUE_TYPE_NUMBER);

    wyvern_gate__native__canvas__reset(vm, fn, args, userData);

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    cr->width = matte_value_as_number(store, args[0]);
    cr->height = matte_value_as_number(store, args[1]);
    
    if (cr->width < 1) cr->width = 1;
    if (cr->height < 1) cr->height = 1;
    
    free(cr->canvas);
    cr->canvas = (uint32_t*)calloc(sizeof(uint32_t), cr->width * cr->height);
    
    uint32_t i;
    for(i = 0; i < cr->frames->size; ++i) {
        uint32_t * frame = matte_array_at(cr->frames, uint32_t *, i);
        free(frame);
        frame = (uint32_t*)calloc(sizeof(uint32_t), cr->width * cr->height);
        matte_array_at(cr->frames, uint32_t *, i) = frame;
    }

    
    matteValue_t w = matte_store_new_value(store);
    matteValue_t h = matte_store_new_value(store);
    
    matte_value_into_number(store, &w, cr->width);
    matte_value_into_number(store, &h, cr->height);
    
    matte_value_object_set_key_string(
        store,
        cr->self,
        MATTE_VM_STR_CAST(vm, "width"),
        w
    );

    matte_value_object_set_key_string(
        store,
        cr->self,
        MATTE_VM_STR_CAST(vm, "height"),
        h
    );
    return matte_store_new_value(store);
    
}

static matteValue_t wyvern_gate__native__canvas__movePen(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[1], MATTE_VALUE_TYPE_NUMBER);

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    cr->penx = matte_value_as_number(store, args[0]);
    cr->peny = matte_value_as_number(store, args[1]);   
    return matte_store_new_value(store);
}

static matteValue_t wyvern_gate__native__canvas__movePenRelative(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[1], MATTE_VALUE_TYPE_NUMBER);

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    cr->penx += matte_value_as_number(store, args[0]);
    cr->peny += matte_value_as_number(store, args[1]);   
    return matte_store_new_value(store);
}

static void drawChar(WyvGateCanvas * cr, uint32_t ch) {
    if (cr->penx < 0 || cr->penx >= cr->width || cr->peny < 0 || cr->peny >= cr->height) 
      return;
    cr->currentFrame[cr->penx + cr->peny * cr->width] = ch;
}

static void drawText(WyvGateCanvas * cr, const matteString_t * text) {
    int left = cr->penx;
    uint32_t i;
    for(i = 0; i < matte_string_get_length(text); ++i) {
        drawChar(cr, matte_string_get_char(text, i));
        cr->penx += 1;
    }
    cr->penx = left;
}


static matteValue_t wyvern_gate__native__canvas__renderBarAsString(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[1], MATTE_VALUE_TYPE_NUMBER);



    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    
    int width = matte_value_type(args[0]) == MATTE_VALUE_TYPE_EMPTY ? 
      12
        :
      matte_value_as_number(store, args[0])
    ;

    uint32_t emptyChar = matte_value_type(args[3]) == MATTE_VALUE_TYPE_EMPTY ? 
      0x2581
        :
      matte_string_get_char(matte_value_string_get_string_unsafe(store, args[3]), 0)
    ;


    uint32_t auxFillCharacter = matte_value_type(args[5]) == MATTE_VALUE_TYPE_EMPTY ? 
      '|'
        :
      matte_string_get_char(matte_value_string_get_string_unsafe(store, args[5]), 0)
    ;
    
    
    double fillFraction = matte_value_as_number(store, args[1]);

    uint32_t character = matte_value_type(args[2]) != MATTE_VALUE_TYPE_STRING ? 
      9619 // (block character)
        :
      matte_string_get_char(matte_value_string_get_string_unsafe(store, args[2]), 0)
    ;
    
    float ratio = fillFraction;
    if (ratio > 1) ratio = 1;
    if (ratio < 0) ratio = 0;

    int numFilled = ((width - 2) * (ratio));
    if (fillFraction > 0 && numFilled < 1) numFilled = 1;
    
    matteString_t * out = matte_string_create_from_c_str(" ");
    uint32_t i;
    for(i = 0; i < numFilled; ++i) {
        matte_string_append_char(out, character);
    }
     
    if (matte_value_type(args[4]) == MATTE_VALUE_TYPE_NUMBER) {
        double auxRatio = matte_value_as_number(store, args[4]);
        if (auxRatio > 1) auxRatio = 1;
        if (auxRatio < 0) auxRatio = 0;
            
        int numFilledAux = ((int)((width - 2) * (auxRatio))) - numFilled;
        if (numFilledAux < 0) numFilledAux = 0;
        for(i = 0; i < numFilledAux; ++i) { 
            matte_string_append_char(out, auxFillCharacter);
        }
        numFilled += numFilledAux;
    }
    
    for(i = 0; i < width - numFilled - 2; ++i) {
        matte_string_append_char(out, emptyChar); // low block
    }
    matte_string_append_char(out, ' ');

    matteValue_t v = matte_store_new_value(store);
    matte_value_into_string(store, &v, out);
    matte_string_destroy(out);
    
    return v;

}




static void renderFrame(
    WyvGateCanvas * cr,
    int top,
    int left,
    int width,
    int height 
) {


    // TOP LINE
    cr->penx = left;
    cr->peny = top;
    
    drawChar(cr, CHAR__CORNER_TOPLEFT);
    cr->penx += 1;
    
    uint32_t x;
    for(x = 2; x < width; ++x) {
        drawChar(cr, CHAR__TOP);
        cr->penx += 1;   
    }
    drawChar(cr, CHAR__CORNER_TOPRIGHT);

    
    // NLINES
    uint32_t y;
    for(y = 1; y < height - 1; ++y) {
      cr->penx = left;
      cr->peny = top+y;
      
      drawChar(cr, CHAR__SIDE);
      cr->penx += 1;

      for(x = 2; x < width; ++x) {
        drawChar(cr, ' ');  
        cr->penx += 1;
      }
      drawChar(cr, CHAR__SIDE);
    }


    // BOTTOM LINE
    cr->penx = left;
    cr->peny = top+(height-1);
    
    drawChar(cr, CHAR__CORNER_BOTTOMLEFT);
    cr->penx += 1;
    for(x = 2; x < width; ++x) {
      drawChar(cr, CHAR__BOTTOM);  
      cr->penx += 1;
          
    }
    drawChar(cr, CHAR__CORNER_BOTTOMRIGHT);

}



static matteValue_t wyvern_gate__native__canvas__renderFrame(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[1], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[2], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[3], MATTE_VALUE_TYPE_NUMBER);

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    
    renderFrame(
        cr,
        matte_value_as_number(store, args[0]),
        matte_value_as_number(store, args[1]),
        matte_value_as_number(store, args[2]),
        matte_value_as_number(store, args[3])
    );
    

    return matte_store_new_value(store);
}

static matteArray_t * refitLines(matteVM_t * vm, WyvGateCanvas * cr, matteValue_t input, int MAX_WIDTH) {
    matteStore_t * store = matte_vm_get_store(vm);

    matteArray_t * lines = matte_array_create(sizeof(matteString_t*));
    uint32_t count = matte_value_object_get_number_key_count(store, input);
    uint32_t i;
    for(i = 0; i < count; ++i) {
        matteValue_t v = matte_value_object_access_index(store, input, i);
        if (matte_value_type(v) == MATTE_VALUE_TYPE_STRING) {
            const matteString_t * vs = matte_value_string_get_string_unsafe(store, v);
            matteString_t * vc_copy = matte_string_clone(vs);
            matte_array_push(lines, vc_copy);
            if (i != count-1) {
                matteString_t * nl = matte_string_create_from_c_str("\n");
                matte_array_push(lines, nl);
            }
        }
    }


    matteString_t * text = matte_string_create();
    for(i = 0; i < lines->size; ++i) {
        matteString_t * inter = matte_array_at(lines, matteString_t *, i);
        matte_string_concat(text, inter);
        matte_string_destroy(inter);
    }

    matte_array_set_size(lines, 0);    






    matteArray_t * chars = matte_array_create(sizeof(uint32_t));    

    for(i = 0; i < matte_string_get_length(text); ++i) {
        uint32_t word = matte_string_get_char(text, i);

        if (word == '\n') {
            matteString_t * newline = matte_string_create();
            uint32_t n;
            for(n = 0; n < chars->size; ++n) {
                matte_string_append_char(newline, matte_array_at(chars, uint32_t, n));
            }
            matte_array_push(lines, newline);
            matte_array_set_size(chars, 0);
            continue;
        }


        matte_array_push(chars, word);
        if (chars->size >= MAX_WIDTH) {
            matteArray_t * nextLine = matte_array_create(sizeof(uint32_t));
            while(1) {
                uint32_t ch = matte_array_at(chars, uint32_t, chars->size-1);
                if (chars->size < MAX_WIDTH && ch == ' ')
                    break;
                
                matte_array_insert_n(
                    nextLine,
                    0,
                    &ch,
                    1
                );
                if (chars->size <= 1)
                    matte_array_set_size(chars, 0);
                else                    
                    matte_array_set_size(chars, chars->size - 1);
            }
            
            // combine and add to lines
            matteString_t * line = matte_string_create();
            uint32_t n;
            for(n = 0; n < chars->size; ++n) {
                uint32_t ch = matte_array_at(chars, uint32_t, n);
                matte_string_append_char(line, ch);
            }
            matte_array_push(lines, line);
            matte_array_destroy(chars);
            chars = nextLine;
        }        
    }

    matteString_t * line = matte_string_create();
    uint32_t n;
    for(n = 0; n < chars->size; ++n) {
        uint32_t ch = matte_array_at(chars, uint32_t, n);
        matte_string_append_char(line, ch);
    }
    matte_array_push(lines, line);
    matte_string_destroy(text);
    matte_array_destroy(chars);
    return lines;
}


static matteValue_t wyvern_gate__native__canvas__refitLines(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_OBJECT);
    
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    
    int MAX_WIDTH = matte_value_type(args[1]) == MATTE_VALUE_TYPE_EMPTY ?
        cr->width - 4 
      :
        matte_value_as_number(store, args[1])
    ;


    matteArray_t * lines = refitLines(
        vm,
        cr,
        args[0],
        MAX_WIDTH
    );  


    // convert lines into an array of strings
    matteArray_t * linesOut = matte_array_create(sizeof(matteValue_t));
    uint32_t i;
    for(i = 0; i < lines->size; ++i) {
        matteValue_t line = matte_store_new_value(store);
        matte_value_into_string(store, &line, matte_array_at(lines, matteString_t *, i));
        matte_string_destroy(matte_array_at(lines, matteString_t *, i));
        matte_array_push(linesOut, line);
    }

    matteValue_t linesOutV = matte_store_new_value(store);
    matte_value_into_new_object_array_ref(store, &linesOutV, linesOut);
    for(i = 0; i < lines->size; ++i) {
        matte_store_recycle(store, matte_array_at(linesOut, matteValue_t, i));
    }
    matte_array_destroy(linesOut);
    matte_array_destroy(lines);
    return linesOutV;
}


static matteValue_t wyvern_gate__native__canvas__renderTextFrameGeneral(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    
    int bufferHorizontal = 1;
    int bufferVertical   = 1;
    
    if (matte_value_type(args[10]) != MATTE_VALUE_TYPE_EMPTY)
        bufferVertical = matte_value_as_number(store, args[10]);

    if (matte_value_type(args[11]) != MATTE_VALUE_TYPE_EMPTY)
        bufferHorizontal = matte_value_as_number(store, args[11]);


    int WINDOW_BUFFER_HORIZONTAL = 2 + 2*bufferHorizontal;
    int WINDOW_BUFFER_VERTICAL = 2 + 2*bufferVertical;

    int disableFrame = 0;
    if (matte_value_type(args[12]) != MATTE_VALUE_TYPE_EMPTY)
        disableFrame = matte_value_as_boolean(store, args[12]);

    int titleRight = 0;
    if (matte_value_type(args[13]) != MATTE_VALUE_TYPE_EMPTY)
        titleRight = matte_value_as_boolean(store, args[13]);


        
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_OBJECT);
    float topWeight  = matte_value_type(args[2]) == MATTE_VALUE_TYPE_EMPTY ? 0.5 : matte_value_as_number(store, args[2]);
    float leftWeight = matte_value_type(args[3]) == MATTE_VALUE_TYPE_EMPTY ? 0.5 : matte_value_as_number(store, args[3]);
    float hasX = matte_value_type(args[8]) != MATTE_VALUE_TYPE_EMPTY;
    float hasY = matte_value_type(args[9]) != MATTE_VALUE_TYPE_EMPTY;
    matteArray_t * lines;

    // maxWidth
    if (matte_value_type(args[4]) == MATTE_VALUE_TYPE_NUMBER) {
        lines = refitLines(
            vm,
            cr,
            args[0],
            (cr->width - WINDOW_BUFFER_HORIZONTAL) * matte_value_as_number(store, args[4])
        );
    } else {
        lines = matte_array_create(sizeof(matteString_t*));
        uint32_t count = matte_value_object_get_number_key_count(store, args[0]);
        uint32_t i;
        for(i = 0; i < count; ++i) {
            matteValue_t v = matte_value_object_access_index(store, args[0], i);
            if (matte_value_type(v) == MATTE_VALUE_TYPE_STRING) {
                const matteString_t * vs = matte_value_string_get_string_unsafe(store, v);
                matteString_t * vc_copy = matte_string_clone(vs);
                matte_array_push(lines, vc_copy);
            }
        }
 
    }
    
    const matteString_t * title = matte_value_type(args[1]) == MATTE_VALUE_TYPE_STRING ?
        matte_value_string_get_string_unsafe(store, args[1])
      :
        NULL 
    ;
    
    int width = title ? matte_string_get_length(title) + 2 : 0;

    if (matte_value_type(args[6]) == MATTE_VALUE_TYPE_NUMBER) {
        if (width < matte_value_as_number(store, args[6]))
            width = matte_value_as_number(store, args[6]);
    }
    
    uint32_t i;
    for(i = 0; i < lines->size; ++i) {
        uint32_t len = matte_string_get_length(matte_array_at(lines, matteString_t*, i));
        if (len > width)
            width = len;
    }
    
    
    int left = hasX ? matte_value_as_number(store, args[8]) : (cr->width - (width + WINDOW_BUFFER_HORIZONTAL)) * leftWeight;
    width = width + WINDOW_BUFFER_HORIZONTAL;
    int top = hasY ? matte_value_as_number(store, args[9]) : (cr->height - (lines->size + WINDOW_BUFFER_VERTICAL)) * topWeight;
    int height = lines->size + WINDOW_BUFFER_VERTICAL;
    
    if (top < 0) top = 0;
    if (left < 0) left = 0;
    
    if (disableFrame ==  0)
        renderFrame(
            cr,
            top, left, width, height
        );
    
    for(i = 0; i < lines->size; ++i) {
        cr->penx = left+ 1+bufferHorizontal;
        cr->peny = top + 1+bufferVertical + i;
        
        drawText(cr, matte_array_at(lines, matteString_t *, i));
    }
    
    if (title && matte_string_get_length(title) > 0) {
        if (titleRight) {
            cr->penx = left+width-(1+bufferHorizontal+(WINDOW_BUFFER_HORIZONTAL/2)+matte_string_get_length(title));
        } else {
            cr->penx = left+1+bufferHorizontal;
        }
        cr->peny = top;
        matteString_t * titleFull = matte_string_create_from_c_str(
            "[%s]",
            matte_string_get_c_str(title)
        ); 
        drawText(cr, titleFull);
        matte_string_destroy(titleFull);
    }
    
    if (matte_value_type(args[7]) == MATTE_VALUE_TYPE_STRING) {
        const matteString_t * notchText = matte_value_string_get_string_unsafe(store, args[7]);
        cr->penx = left+width-2-(matte_string_get_length(notchText));
        cr->peny = top+height-1;
        drawText(cr, notchText);
    }
    
    matteValue_t out = matte_store_new_value(store);
    matte_value_into_new_object_ref(store, &out);
    
    matteValue_t temp = matte_store_new_value(store);
    
    matte_value_into_number(store, &temp, left);
    matte_value_object_set_key_string(
        store,
        out,
        MATTE_VM_STR_CAST(vm, "left"),
        temp
    );
    
    matte_value_into_number(store, &temp, top);
    matte_value_object_set_key_string(
        store,
        out,
        MATTE_VM_STR_CAST(vm, "top"),
        temp
    );

    matte_value_into_number(store, &temp, width);
    matte_value_object_set_key_string(
        store,
        out,
        MATTE_VM_STR_CAST(vm, "width"),
        temp
    );

    matte_value_into_number(store, &temp, height);
    matte_value_object_set_key_string(
        store,
        out,
        MATTE_VM_STR_CAST(vm, "height"),
        temp
    );
    
    for(i = 0; i < lines->size; ++i) {
        matte_string_destroy(matte_array_at(lines, matteString_t *, i));
    }
    matte_array_destroy(lines);

    return out;

    
}






static matteValue_t wyvern_gate__native__canvas__newFramebuffer(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    uint32_t * framebuffer = (uint32_t *)calloc(sizeof(uint32_t), cr->width * cr->height);
    uint32_t id;
    if (cr->idStatePool_dead->size) {
        id = matte_array_at(cr->idStatePool_dead, uint32_t, cr->idStatePool_dead->size-1);
        matte_array_set_size(cr->idStatePool_dead, cr->idStatePool_dead->size-1);
    } else {
        id = cr->idStatePool++;
    }
    
    matte_array_push(cr->frames_id, id);
    matte_array_push(cr->frames, framebuffer);

    matteValue_t out = matte_store_new_value(store);
    matte_value_into_number(store, &out, id);
    return out;
}

static void fill(WyvGateCanvas * cr, uint32_t with) {
    if (with == 0) with = ' ';
    uint32_t i;
    for(i = 0; i < cr->width * cr->height; ++i) {
        cr->currentFrame[i] = with;
    }
}

static void canvasClear(WyvGateCanvas * cr) {
    memset(cr->currentFrame, 0, cr->width * cr->height * sizeof(uint32_t));
}

static matteValue_t wyvern_gate__native__canvas__removeFramebuffer(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    CHECK_ARG(args[0], MATTE_VALUE_TYPE_NUMBER);
    uint32_t id = matte_value_as_number(store, args[0]);
    
    uint32_t i;
    for(i = 0; i < cr->frames_id->size; ++i) {
        if (id == matte_array_at(cr->frames_id, uint32_t, i)) {
            matte_array_remove(cr->frames_id, i);
            uint32_t * buffer = matte_array_at(cr->frames, uint32_t *, i);
            free(buffer);
            matte_array_remove(cr->frames, i);
            matte_array_push(cr->idStatePool_dead, id);            
            return matte_store_new_value(store);

        }
    }
    return matte_store_new_value(store);
}


static matteValue_t wyvern_gate__native__canvas__setFramebufferList(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    CHECK_ARG(args[0], MATTE_VALUE_TYPE_OBJECT);

    matte_array_set_size(cr->currentSet, 0);
    
    uint32_t len = matte_value_object_get_number_key_count(store, args[0]);
    uint32_t i;
    for(i = 0; i < len; ++i) {
        matteValue_t v = matte_value_object_access_index(store, args[0], i);
        uint32_t vi = matte_value_as_number(store, v);
        matte_array_push(cr->currentSet, vi);
    }
    return matte_store_new_value(store);
}


static matteValue_t wyvern_gate__native__canvas__printFramebuffer(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    CHECK_ARG(args[0], MATTE_VALUE_TYPE_NUMBER);
    uint32_t id = matte_value_as_number(store, args[0]);
    
    uint32_t i;
    for(i = 0; i < cr->frames_id->size; ++i) {
        if (id == matte_array_at(cr->frames_id, uint32_t, i)) {
            uint32_t * buffer = matte_array_at(cr->frames, uint32_t *, i);
            
            uint32_t x, y;
            
            for(y = 0; y < cr->height; ++y) {
                for(x = 0; x < cr->width; ++x) {
                    uint32_t c = buffer[x + y * cr->width];
                    if (c == 0) {
                        printf("0"); 
                    } else {
                        printf("%c", (char)c);                     
                    }
                }
                printf("\n");
            }
            
            return matte_store_new_value(store);

        }
    }
    return matte_store_new_value(store);
}


#define COLOR_FILTER_PREFIX "\x1b["
#define COLOR_FILTER_PREFIX_END "m"
#define COLOR_FILTER_SUFFIX "\x1b[37m"
#define COLOR_FILTER_BUFFER_SIZE (2+1+2+4+1)

// really basic string insert with no checking
static char * str_insert(char * str, const char * sub) {
    int sublen = strlen(sub);
    memmove(str + sublen, str, strlen(str));
    memcpy(str, sub, sublen);
    return str + sublen;
}

const char * wyvern_gate__native__renderLines_color_filter(
    matteVM_t * vm,
    matteStore_t * store,
    matteValue_t hints,
    matteValue_t colors,
    const matteString_t * line
) {
    
    if (matte_value_type(hints) == MATTE_VALUE_TYPE_OBJECT) {
        static char * output = NULL;
        if (output != NULL) {
            free(output);
        }
        uint32_t count = matte_value_object_get_number_key_count(store, hints);
        // Precise worst case (if im doing it right, else Vulnerability Introduced)
        output = calloc(
            1, 
            matte_string_get_utf8_length(line) + 
            count*COLOR_FILTER_BUFFER_SIZE+1
        );
        memcpy(output, matte_string_get_utf8_data(line), matte_string_get_utf8_length(line));
        
        
        uint32_t i;
        for(i = 0; i < count; ++i) {
            matteValue_t key = matte_value_object_access_index(store, hints, i);
            CHECK_ARG(key, MATTE_VALUE_TYPE_STRING);
            
            const matteString_t * keystr = matte_value_string_get_string_unsafe(store, key);
            char * s = strstr(output, matte_string_get_c_str(keystr));

            // first occurrence 
            if (s) {
                // check if already colored, skip if so
                char * marker = s - 5;
                if (marker >= output && marker[0] == '\x1b') continue;
                
                
                matteValue_t indexVal = matte_value_object_access_string(store, colors, keystr);
                if (matte_value_type(indexVal) == MATTE_VALUE_TYPE_NUMBER) {
                    const char * color = "37";
                    switch((int)matte_value_as_number(store, indexVal)) {
                      case 0: color = "31"; break; // Red
                      case 1: color = "32"; break; // Green              
                      case 2: color = "33"; break; // Yellow           
                      case 3: color = "34"; break; // Blue           
                      case 4: color = "35"; break; // Magenta            
                      case 5: color = "36"; break; // Cyan         

                      case 6: color = "37"; break;                    

                      case 7:  color = "90"; break; // Gray                   
                      case 8:  color = "91"; break; // Bright red                   
                      case 9:  color = "92"; break; // Bright green                
                      case 10: color = "93"; break; // Bright yellow                
                      case 11: color = "94"; break; // Bright blue                
                      case 12: color = "95"; break; // Bright magenta               
                      case 13: color = "96"; break; // Bright Cyan            
                      default:;
                    }
                    
                    s = str_insert(s, COLOR_FILTER_PREFIX);
                    s = str_insert(s, color);
                    s = str_insert(s, COLOR_FILTER_PREFIX_END);
                    s += strlen(matte_string_get_c_str(keystr));
                    str_insert(s, COLOR_FILTER_SUFFIX);
                }
            }
        }
        return output;
    } else {
        return matte_string_get_c_str(line);
    }
}

static matteValue_t wyvern_gate__native__renderLines(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {

    matteStore_t * store = matte_vm_get_store(vm);

    CHECK_ARG(args[0], MATTE_VALUE_TYPE_OBJECT);
    matteValue_t keys = matte_store_new_value(store);
    
    if (matte_value_type(args[1]) == MATTE_VALUE_TYPE_OBJECT) {
        matteValue_t order = matte_value_object_access_string(store, args[1], MATTE_VM_STR_CAST(vm, "__order"));
        int hasOrder = matte_value_type(order) == MATTE_VALUE_TYPE_OBJECT;
        matte_store_recycle(store, keys);
        if (hasOrder) {
            keys = order;
        } else {
            keys = matte_value_object_keys(store, args[1]);
        }
        matte_value_object_push_lock(store, keys);
    }


    uint32_t size = matte_value_object_get_number_key_count(store, args[0]);
    
    uint32_t i;
    for(i = 0; i < size; ++i) { 
        matteValue_t line = matte_value_object_access_index(store, args[0], i);
        if (matte_value_type(line) != MATTE_VALUE_TYPE_STRING) {
            matte_store_recycle(store, line);
            continue;
        }
        
        const matteString_t * lineS = matte_value_string_get_string_unsafe(store, line);
        
        #ifdef WYVERN_NCURSES
            mvaddstr(i, 0, matte_string_get_c_str(lineS));        
        #else
            printf("%s\n", wyvern_gate__native__renderLines_color_filter(vm, store, keys, args[1], lineS));
        #endif
        matte_store_recycle(store, line);
    }
    #ifdef WYVERN_NCURSES
        refresh();
    #endif
    matte_value_object_pop_lock(store, keys);

    return matte_store_new_value(store);
}




static matteValue_t wyvern_gate__native__canvas__renderToFramebuffer(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    CHECK_ARG(args[0], MATTE_VALUE_TYPE_NUMBER);
    assert(matte_value_is_function(args[1]));


    uint32_t id = matte_value_as_number(store, args[0]);
    
    uint32_t i;
    for(i = 0; i < cr->frames_id->size; ++i) {
        if (id == matte_array_at(cr->frames_id, uint32_t, i)) {
            uint32_t * buffer = matte_array_at(cr->frames, uint32_t *, i);
            uint32_t * lastFrame = cr->currentFrame;
            cr->currentFrame = buffer;
            
            matte_call(
                cr->m,
                args[1],
                NULL
            );                
            
            cr->currentFrame = lastFrame;
            
            return matte_store_new_value(store);
        }
    }
    assert(!"No such frame.");
    return matte_store_new_value(store);
}


static matteValue_t wyvern_gate__native__canvas__renderFramebuffer(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    CHECK_ARG(args[0], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_NUMBER);

    uint32_t id = matte_value_as_number(store, args[0]);
    
    uint32_t i;
    uint32_t * buffer = NULL;
    for(i = 0; i < cr->frames_id->size; ++i) {
        if (id == matte_array_at(cr->frames_id, uint32_t, i)) {
            buffer = matte_array_at(cr->frames, uint32_t *, i);
            break;
        }
    }
    if (buffer == NULL) {
        assert(!"No such frame.");
    }

    uint32_t left = 0;
    uint32_t top = 0;
    if (matte_value_type(args[1]) == MATTE_VALUE_TYPE_NUMBER) {
        left = matte_value_as_number(store, args[1]);
    }

    if (matte_value_type(args[2]) == MATTE_VALUE_TYPE_NUMBER) {
        top = matte_value_as_number(store, args[2]);
    }

  
    int x = left;
    int y = top;
    int endX = cr->width+left;
    int endY = cr->height+top;
    
    if (x < 0) x = 0;
    if (endX > cr->width) endX = cr->width;
    if (y < 0) y = 0;
    if (endY > cr->height) endY = cr->height;
    
      for(; y < endY; ++y) {
        int iterX;
        // you can just memcpy it, you know
        for(iterX = x; iterX < endX; ++iterX) {
            int iter = iterX + y*cr->width;
            cr->currentFrame[iter] = buffer[iter];
        }
    }
    return matte_store_new_value(store);
}



static matteValue_t wyvern_gate__native__canvas__drawText(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_STRING);

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    const matteString_t * text = matte_value_string_get_string_unsafe(store, args[0]);

    drawText(cr, text);
    return matte_store_new_value(store);

}



static matteValue_t wyvern_gate__native__canvas__drawChar(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_STRING);

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    const matteString_t * text = matte_value_string_get_string_unsafe(store, args[0]);

    uint32_t textCh = ' ';
    if (matte_string_get_length(text) && matte_string_get_char(text, 0) != '\n')
        textCh = matte_string_get_char(text, 0);
        
    drawChar(cr, textCh);
    return matte_store_new_value(store);

}


static matteValue_t wyvern_gate__native__canvas__setColorHints(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    
    matte_value_object_push_lock(store, args[0]);
    matte_store_recycle(store, cr->colorHints);
    matte_value_object_pop_lock(store, cr->colorHints);
    cr->colorHints = args[0];
    
    return matte_store_new_value(store);

}



static matteValue_t wyvern_gate__native__canvas__drawRectangle(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_STRING);
    CHECK_ARG(args[1], MATTE_VALUE_TYPE_NUMBER);
    CHECK_ARG(args[2], MATTE_VALUE_TYPE_NUMBER);

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    uint32_t ch = matte_string_get_char(matte_value_string_get_string_unsafe(store, args[0]), 0);
    int width  = matte_value_as_number(store, args[1]);
    int height = matte_value_as_number(store, args[2]);


    int x, y;
    int offsetx = cr->penx;
    int offsety = cr->peny;
    
    for(y = 0; y < height; ++y) {
        cr->peny = offsety + y;
        for(x = 0; x < width; ++x) {
            cr->penx = offsetx + x;
            drawChar(cr, ch);
        }
    }
    
    cr->penx = offsetx;
    cr->peny = offsety;
    return matte_store_new_value(store);
}


static matteValue_t wyvern_gate__native__canvas__erase(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    drawChar(cr, 0);
    return matte_store_new_value(store);
}

static matteValue_t wyvern_gate__native__canvas__writeText(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_STRING);

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    const matteString_t * text = matte_value_string_get_string_unsafe(store, args[0]);

    uint32_t i;
    uint32_t len = matte_string_get_length(text);
    
    for(i = 0; i < len; ++i) {
        drawChar(cr, matte_string_get_char(text, i));
        if (cr->penx >= cr->width) {
            cr->penx = 0;
            cr->peny++;
        } else {
            cr->penx++;
        }
    }
    return matte_store_new_value(store);

}


static matteValue_t wyvern_gate__native__canvas__fill(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    uint32_t ch = 0;
    if (matte_value_type(args[0]) == MATTE_VALUE_TYPE_STRING)
        ch = matte_string_get_char(matte_value_string_get_string_unsafe(store, args[0]), 0);

    fill(cr, ch);
    return matte_store_new_value(store);
}

static matteValue_t wyvern_gate__native__canvas__clear(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    canvasClear(cr);
    return matte_store_new_value(store);
}


static void formatColumn(
    WyvGateCanvas * cr, 
    int column, 
    const matteString_t * text, 
    uint8_t * leftJustifieds, // column index ok!
    matteArray_t * parts,
    matteArray_t * widths
) {



    uint32_t i;
    uint32_t count = abs((int)(matte_string_get_length(text) - matte_array_at(widths, int, column)));
    if (!leftJustifieds[column]) {
        for(
            i = 0; 
            i < count; 
            ++i
        ) {
            matteString_t * sp = matte_string_create_from_c_str(" ");
            matte_array_push(parts, sp);    
        }
    }
    
    matteString_t * c = matte_string_clone(text);
    matte_array_push(parts, c);

    if (leftJustifieds[column]) {
        for(
            i = 0; 
            i < count; 
            ++i
        ) {
            matteString_t * sp = matte_string_create_from_c_str(" ");
            matte_array_push(parts, sp);    
        }
    }
    

}


static matteValue_t wyvern_gate__native__canvas__columnsToLines(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {
    CHECK_ARG(args[0], MATTE_VALUE_TYPE_OBJECT);

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    
    
    uint32_t nColumns = matte_value_object_get_number_key_count(store, args[0]);
    uint8_t * leftJustifieds = (uint8_t*)malloc(nColumns);
    memset(leftJustifieds, 1, nColumns);

    
    if (matte_value_type(args[1]) == MATTE_VALUE_TYPE_OBJECT) {
        uint32_t i;
        for(i = 0; i < nColumns; ++i) {
            leftJustifieds[i] = matte_value_as_boolean(store, matte_value_object_access_index(store, args[1], i));
        }
    }

    int spacing = 1;
    if (matte_value_type(args[2]) == MATTE_VALUE_TYPE_NUMBER) {
        spacing = matte_value_as_number(store, args[2]);
    }

    matteArray_t * lines = matte_array_create(sizeof(matteString_t *));
    matteArray_t * widths = matte_array_create(sizeof(int));
    int rowCount = 0;
    
    uint32_t i;
    for(i = 0; i < nColumns; ++i) {
        matteValue_t lines = matte_value_object_access_index(store, args[0], i);
        CHECK_ARG(lines, MATTE_VALUE_TYPE_OBJECT);
        
        int width = 0;

        uint32_t row;
        uint32_t nLines = matte_value_object_get_number_key_count(store, lines);
        for(row = 0; row < nLines; ++row) {
            matteValue_t lineV = matte_value_object_access_index(store, lines, row);
            CHECK_ARG(lineV, MATTE_VALUE_TYPE_STRING);
            const matteString_t * line = matte_value_string_get_string_unsafe(store, lineV);

            if (matte_string_get_length(line) > width)
                width = matte_string_get_length(line);
                
            if (row+1 > rowCount)
                rowCount = row+1;
            
        }
        
        matte_array_push(widths, width);
    }
    
    
    
    
    matteArray_t * parts = matte_array_create(sizeof(matteString_t *));
    
    
    uint32_t row;
    for(row = 0; row < rowCount; ++row) {
        uint32_t i;
        for(i = 0; i < parts->size; ++i) {
            matte_string_destroy(matte_array_at(parts, matteString_t *, i));
        }
        matte_array_set_size(parts, 0);
        
        
        uint32_t column = 0;
        for(column = 0; column < nColumns; ++column) {
            matteValue_t lines = matte_value_object_access_index(store, args[0], column);
            CHECK_ARG(lines, MATTE_VALUE_TYPE_OBJECT);

            matteValue_t line = matte_value_object_access_index(store, lines, row);;
            CHECK_ARG(line, MATTE_VALUE_TYPE_STRING);

            formatColumn(
                cr, 
                column,
                matte_value_string_get_string_unsafe(store, line),
                
                leftJustifieds,
                parts,
                widths
            );
            
            for(i = 0; i < spacing; ++i) {
                matteString_t * str = matte_string_create_from_c_str(" ");
                matte_array_push(parts, str);
            }
        }
        
        matteString_t * fullLine = matte_string_create();
        for(i = 0; i < parts->size; ++i) {
            matte_string_concat(fullLine, matte_array_at(parts, matteString_t *, i));
        }
        matte_array_push(lines, fullLine);
    }
    
    for(i = 0; i < parts->size; ++i) {
        matte_string_destroy(matte_array_at(parts, matteString_t *, i));
    }
    matte_array_destroy(parts);
    
    
    
    // convert lines into matte value array
    matteValue_t output = matte_store_new_value(store);
    matte_value_into_new_object_ref(store, &output);
    for(i = 0; i < lines->size; ++i) {
        matteValue_t line = matte_store_new_value(store);
        matte_value_into_string(store, &line, matte_array_at(lines, matteString_t *, i));
        matte_string_destroy(matte_array_at(lines, matteString_t *, i));
        
        matte_value_object_push(store, output, line);
        matte_store_recycle(store, line);
    }

    matte_array_destroy(lines);
    matte_array_destroy(widths);
    free(leftJustifieds);
    return output;

}


static matteValue_t wyvern_gate__native__canvas__addEffect(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    assert(matte_value_is_function(args[0]));
    matte_value_object_push_lock(store, args[0]);

    matte_array_push(cr->effects, args[0]);

    return matte_store_new_value(store);
}

static matteValue_t wyvern_gate__native__canvas__hasEffects(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {

    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    matteValue_t output = matte_store_new_value(store);
    matte_value_into_boolean(store, &output, matte_array_get_size(cr->effects) > 0);

    return output;
}

static void pushToScreen(
    WyvGateCanvas * cr,
    matteVM_t * vm,
    matteStore_t * store,
    int renderNow
) {
    if (cr->freeze) return;
    matteValue_t onCommit = matte_value_object_access_string(
        store,
        cr->self,
        MATTE_VM_STR_CAST(vm, "onCommit")
    );
    
    if (!matte_value_is_function(onCommit)) return;
    matteValue_t lines_output = matte_store_new_value(store);
    matte_value_into_new_object_ref(store, &lines_output);
    matte_value_object_push_lock(store, lines_output);
    
    uint32_t row, n;
    for(row = 0; row < cr->height; ++row) {
        matteString_t * next = matte_string_create();
        
        for(n = row*cr->width; n < (row+1)*cr->width; ++n) {
            matte_string_append_char(next, cr->canvas[n]);
        }
        
        matteValue_t nextV = matte_store_new_value(store);
        matte_value_into_string(store, &nextV, next);
        matte_string_destroy(next);
        
        matte_value_object_push(store, lines_output, nextV);
        matte_store_recycle(store, nextV);
    }

    
    if (renderNow) {
        matteValue_t renderNowV = matte_store_new_value(store);
        matte_value_into_boolean(store, &renderNowV, renderNow);
        matte_call(
            cr->m,
            onCommit,
            
            "lines", lines_output,
            "colorHints", cr->colorHints,
            "renderNow", renderNowV,
            NULL
        );    
    
    } else {  
        matte_call(
            cr->m,
            onCommit,
            
            "colorHints", cr->colorHints,
            "lines", lines_output,
            NULL
        );     
    }
    matte_value_object_pop_lock(store, lines_output);
     
}


static matteValue_t wyvern_gate__native__canvas__update(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {


    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);

    if (cr->effects->size == 0)
        return matte_store_new_value(store);

    composite(cr);
    
    // draw effects on real canvas that has been finalized
    {
        uint32_t * oldFrame = cr->currentFrame;
        cr->currentFrame = cr->canvas;
        
        uint32_t i;
        for(i = 0; i < cr->effects->size; ++i) {
            matteValue_t res = matte_call(
                cr->m,
                matte_array_at(cr->effects, matteValue_t, i),
                NULL
            );
            
            if (matte_value_type(res) == MATTE_VALUE_TYPE_NUMBER && matte_value_as_number(store, res) == EFFECT_FINISHED) {
                matte_value_object_pop_lock(store, matte_array_at(cr->effects, matteValue_t, i));
                matte_array_remove(cr->effects, i);
                i--;
            }
        }
        cr->currentFrame = oldFrame;
    }    
    pushToScreen(cr, vm, store, 0);
    


    return matte_store_new_value(store);
}


static matteValue_t wyvern_gate__native__canvas__commit(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userData
) {


    WyvGateCanvas * cr = (WyvGateCanvas *)userData;
    matteStore_t * store = matte_vm_get_store(vm);
    
    int renderNow = 0;
    if (matte_value_type(args[0]) == MATTE_VALUE_TYPE_BOOLEAN) {
        renderNow = matte_value_as_boolean(store, args[0]);
    }
    
    if (cr->effects->size > 0 && (renderNow != 1))
        return matte_store_new_value(store);

    composite(cr);    
    pushToScreen(cr, vm, store, 0);


    return matte_store_new_value(store);
}




static matteValue_t wyvern_gate__native__canvas(
    matteVM_t * vm,
    matteValue_t fn,
    const matteValue_t * args,
    void * userDataIn
) {
    matteStore_t * store = matte_vm_get_store(vm);
    matteValue_t a = matte_store_new_value(store);
    matte_t * userData = (matte_t *) userDataIn;
    matte_value_into_new_object_ref(store, &a);
    
    WyvGateCanvas * cr = (WyvGateCanvas*)calloc(1, sizeof(WyvGateCanvas));
    cr->self = a;
    cr->penx = 0;
    cr->peny = 0;
    cr->width = 80;
    cr->height = 24;
    cr->m = userData;
    
    cr->canvas = (uint32_t*)calloc(cr->width * cr->height, sizeof(uint32_t));
    cr->frames = matte_array_create(sizeof(uint32_t *));
    cr->frames_id = matte_array_create(sizeof(uint32_t));

    cr->noFrame = (uint32_t*)calloc(cr->width * cr->height, sizeof(uint32_t));
    cr->currentFrame = cr->noFrame;
    cr->currentSet = matte_array_create(sizeof(uint32_t));

    cr->idStatePool = 0;
    cr->idStatePool_dead = matte_array_create(sizeof(uint32_t));
    cr->effects = matte_array_create(sizeof(matteValue_t));
    cr->colorHints = matte_store_new_value(store);

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__reset",
        wyvern_gate__native__canvas__reset,
        cr,
        NULL
    );


    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__resize",
        wyvern_gate__native__canvas__resize,
        cr,
        
        "width",
        "height",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__movePen",
        wyvern_gate__native__canvas__movePen,
        cr,
        
        "x",
        "y",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__movePenRelative",
        wyvern_gate__native__canvas__movePenRelative,
        cr,
        
        "x",
        "y",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__renderBarAsString",
        wyvern_gate__native__canvas__renderBarAsString,
        cr,
        
        "width",
        "fillFraction",
        "character",
        "emptyCharacter",
        "auxFillFraction",
        "auxFillCharacter",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__renderFrame",
        wyvern_gate__native__canvas__renderFrame,
        cr,
        
        "top",
        "left",
        "width",
        "height",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__refitLines",
        wyvern_gate__native__canvas__refitLines,
        cr,
        
        "input",
        "maxWidth",
        NULL
    );


    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__renderTextFrameGeneral",
        wyvern_gate__native__canvas__renderTextFrameGeneral,
        cr,
        
        "lines",
        "title",
        "topWeight",
        "leftWeight",
        "maxWidth",
        "maxHeight",
        "minWidth",
        "notchText",
        "x",
        "y",
        "bufferVertical",
        "bufferHorizontal",
        "disableFrame",
        "titleRight",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__freeze",
        wyvern_gate__native__canvas__freeze,
        cr,
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__thaw",
        wyvern_gate__native__canvas__thaw,
        cr,
        NULL
    );


    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__newFramebuffer",
        wyvern_gate__native__canvas__newFramebuffer,
        cr,
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__removeFramebuffer",
        wyvern_gate__native__canvas__removeFramebuffer,
        cr,
        
        "id",
        NULL
    );
    
    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__setFramebufferList",
        wyvern_gate__native__canvas__setFramebufferList,
        cr,
        
        "ids",
        NULL
    );    

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__printFramebuffer",
        wyvern_gate__native__canvas__printFramebuffer,
        cr,
        
        "id",
        NULL
    );


    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__setColorHints",
        wyvern_gate__native__canvas__setColorHints,
        cr,
        
        "hints",
        NULL
    );


    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__renderToFramebuffer",
        wyvern_gate__native__canvas__renderToFramebuffer,
        cr,
        
        "id",
        "render",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__renderFramebuffer",
        wyvern_gate__native__canvas__renderFramebuffer,
        cr,
        
        "id",
        "x",
        "y",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__drawText",
        wyvern_gate__native__canvas__drawText,
        cr,
        
        "text",
        NULL
    );
    
    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__drawChar",
        wyvern_gate__native__canvas__drawChar,
        cr,
        
        "text",
        NULL
    );    

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__drawRectangle",
        wyvern_gate__native__canvas__drawRectangle,
        cr,
        
        "text",
        "width",
        "height",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__erase",
        wyvern_gate__native__canvas__erase,
        cr,
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__writeText",
        wyvern_gate__native__canvas__writeText,
        cr,
        
        "text",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__clear",
        wyvern_gate__native__canvas__clear,
        cr,
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__fill",
        wyvern_gate__native__canvas__fill,
        cr,
        
        "with",
        NULL
    );

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__columnsToLines",
        wyvern_gate__native__canvas__columnsToLines,
        cr,
        
        "columns",
        "leftJustifieds",
        "spacing",
        NULL
    );


    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__addEffect",
        wyvern_gate__native__canvas__addEffect,
        cr,
        
        "effect",
        NULL
    );
    
    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__hasEffects",
        wyvern_gate__native__canvas__hasEffects,
        cr,
        
        NULL
    );    

    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__update",
        wyvern_gate__native__canvas__update,
        cr,
        
        NULL
    );


    matte_add_external_function(
        userData,
        "wyvern_gate__native__canvas__commit",
        wyvern_gate__native__canvas__commit,
        cr,
        
        NULL
    );
    
    #ifdef WYVERN_NCURSES
        setlocale(LC_ALL, "");
        nc = initscr();
        curs_set(0);
    #endif

    return a;
}


void wyvern_gate_add_native(matte_t * m) {
    get_canonical_cwd();

    matte_add_external_function(
        m,
        "wyvern_gate__native__bfs",
        wyvern_gate__native__bfs,
        m,
        
        "scenery",
        "startX",
        "startY",
        "goalX",
        "goalY",
        "corners",
        NULL
    );


    matte_add_external_function(
        m,
        "wyvern_gate__native__getchWait",
        wyvern_gate__native__getchWait,
        m,
        
        
        "wait",
        NULL
    );


    matte_add_external_function(
        m,
        "wyvern_gate__native__canvas",
        wyvern_gate__native__canvas,
        m,
        NULL
    );

    matte_add_external_function(
        m,
        "wyvern_gate__native__writeDataText",
        wyvern_gate__native__writeDataText,
        NULL,
        
        "name",
        "string",
        NULL
    );

    matte_add_external_function(
        m,
        "wyvern_gate__native__readDataText",
        wyvern_gate__native__readDataText,
        NULL,
        
        "name",
        NULL
    );

    matte_add_external_function(
        m,
        "wyvern_gate__native__listDataText",
        wyvern_gate__native__listDataText,
        NULL,
        NULL
    );

    matte_add_external_function(
        m,
        "wyvern_gate__native__renderLines",
        wyvern_gate__native__renderLines,
        NULL,
        
        "lines",
        "colorHints",
        NULL
    );

}

