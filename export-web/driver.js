(function() {


    /*
    @:CURSOR_ACTIONS = {
        LEFT : 0,
        UP : 1,
        RIGHT : 2,
        DOWN : 3,
        CONFIRM : 4,
        CANCEL : 5
    };

    */

    // reads a binary file
    const readBinary = function(name, onLoad) {
        const req = new XMLHttpRequest();
        req.open("GET", name, true);
        req.responseType = "arraybuffer";

        req.onload = (event) => {
            const arrayBuffer = req.response; // Note: not req.responseText
            if (arrayBuffer) {
                onLoad(arrayBuffer);
            };
        }
        req.send(null);
    };

    

    var matteListIndex = 0;

    const mattePreloadedBytecode = {};

    const matte = Matte.newVM(
        function(name, alias) {
            var out = mattePreloadedBytecode[alias];
            if (out == undefined) {
                return mattePreloadedBytecode[name];
            }
            return out;
        },
        function(value) {
            console.log(value);
        },
    );

    matte.unhandledError = function(file, line, value) {
        Worker.throwMatteError(matte.store.valueObjectAccessString(value, 'summary'));
    };  
    



    matte.setExternalFunction('external_onStartCommit', [], function(fn, args) {
        return matte.store.createEmpty();        
    });

    matte.setExternalFunction('external_onEndCommit', ['colorsHints'],function(fn, args) {
        const colorHintsTranslate = {}
        if (matte.store.valueIsEmpty(args[0]) == false) {
            const keys = matte.store.valueObjectKeys(args[0]);
            const len = matte.store.valueObjectGetNumberKeyCount(keys);
            for(var i = 0; i < len; ++i) {
                const key = matte.store.valueObjectAccessIndex(keys, i);
                const mv = matte.store.valueObjectAccessString(args[0], key);
                
                if (key == '__order') {
                    const v = [];
                    colorHintsTranslate['__order'] = v;
                    const orderLen = matte.store.valueObjectGetNumberKeyCount(mv);
                    for(var n = 0; n < orderLen; ++n) {
                        v.push(matte.store.valueAsString(matte.store.valueObjectAccessIndex(mv, n)));
                    }
                } else {
                    colorHintsTranslate[key] = matte.store.valueAsNumber(mv);
                }
            }
        }
    
        Worker.send(colorHintsTranslate);
        return matte.store.createEmpty();            
    });


    matte.setExternalFunction('external_onCommitText', ['a'],function(fn, args) {
        Worker.newLine(args[0]);
        return matte.store.createEmpty();        
    });

    matte.setExternalFunction('external_onSaveState', ['name', 'string'], function(fn, args) {
        const name = args[0];
        Worker.save(
            name,
            args[1]
        );
        return matte.store.createEmpty();            
    });

      
    matte.setExternalFunction('external_onLoadState', ['name'], function(fn, args) {
        const s = Worker.load(args[0]);
        if (s == undefined) return matte.store.createString('');
        return matte.store.createString(s);
    });      

    matte.setExternalFunction('external_onListSlots', ['a', 'b'], function(fn, args) {
        const names = Worker.list();
        const argsA = [];
       
        for(var i = 0; i < names.length; ++i) {
            argsA.push(
                matte.store.createString(
                    names[i]
                )
            )
        }
        return matte.store.createObjectArray(argsA);            
    });
    
    
    matte.setExternalFunction('external_onPlaySFX', ['a'], function(fn, args) {
        Worker.playSFX(args[0]);         
    });    

    matte.setExternalFunction('external_onPlayBGM', ['a', 'b'], function(fn, args) {
        Worker.playBGM(args[0], args[1]);         
    });    
    




    matte.setExternalFunction('external_getInput', [], function(fn, args) {
        const val = Worker.nextInput();

        if (val == null) return matte.store.createEmpty();
        return matte.store.createNumber(val);
    });
    
    var modListSrc = {};
    matte.setExternalFunction('external_getModDirs', [], function(fn, args) {
        const vals = [];
        const modList = Object.keys(modListSrc)
        for(var i = 0; i < modList.length; ++i) {
            vals.push(matte.store.createString(modList[i]));
        }
        return matte.store.createObjectArray(vals);
    });    


    var loopFn;
    matte.setExternalFunction('external_setLoopIter', [], function(fn, args) {
        if (loopFn != undefined) return;
        
        loopFn = args[0];
        setInterval(function() {
          matte.callFunction(loopFn, [], []);
        }, 30); //1000 * (1 / 40.0))
    });



    matte.setExternalFunction('external_preloadJSONText', [], function(fn, args) {
        const vals = matte.store.createObject();
        const keysRaw = Object.keys(mattePreloadedBytecode);
        const dec = new TextDecoder("utf-8")
        for(var i = 0; i < keysRaw.length; ++i) {
            if (keysRaw[i].search('.json') != -1) {
                matte.store.valueObjectSet(
                    vals,
                    matte.store.createString(
                        keysRaw[i]
                    ),
                    matte.store.createString(
                        dec.decode(mattePreloadedBytecode[keysRaw[i]])
                    ),
                    0
                );
            }
        }
        return vals;
        
    });


    matte.setExternalFunction('external_onQuit', [], function(fn, args) {
        Worker.quit();
    });



    ////////// BFS_NATIVE ///////////
    
    const bfs_q = [];
    const bfs_visited = [];
    matte.setExternalFunction('wyvern_gate__native__bfs', [
        "scenery",
        "startX",
        "startY",
        "goalX",
        "goalY",
        "corners"     
    ], function(fn, args) {
        const store = matte.store;

        const scenery = args[0];
        const startX = store.valueAsNumber(args[1]);
        const startY = store.valueAsNumber(args[2]);
        const goalX = store.valueAsNumber(args[3]);
        const goalY = store.valueAsNumber(args[4]);
        const corners = store.valueAsBoolean(args[5]);
    
        const posToID = function(x, y) {
          return {id: ''+x+','+y, x:x, y:y};
        }
        
        const isIDEqual = function(a, b) {
          return a.id == b.id
        }
    
        const aStarNewNode = function(x, y) {
            const sceneryValue = matte.callFunction(
                scenery, 
                [store.createNumber(x), store.createNumber(y)],
                ['x', 'y']
            );
            const sceneryValueNumber = store.valueAsNumber(sceneryValue);
            if (!(sceneryValueNumber & 0x010000))
                return posToID(x, y);
            return {x:0xffffffff, y:0xffffffff}
        }

        var aStarGetNeighbors;
        if (corners) {
            aStarGetNeighbors = function(neighbors, current) {
                neighbors.length = 0;
                const x = current.x;
                const y = current.y;
                
                var i;
                i = aStarNewNode(x+1, y+1); if (i != undefined) neighbors.push(i);
                i = aStarNewNode(x+1, y-1); if (i != undefined) neighbors.push(i);
                i = aStarNewNode(x-1, y+1); if (i != undefined) neighbors.push(i);
                i = aStarNewNode(x-1, y-1); if (i != undefined) neighbors.push(i);

                i = aStarNewNode(x-1, y  ); if (i != undefined) neighbors.push(i);
                i = aStarNewNode(x+1, y  ); if (i != undefined) neighbors.push(i);
                i = aStarNewNode(x  , y+1); if (i != undefined) neighbors.push(i);
                i = aStarNewNode(x  , y-1); if (i != undefined) neighbors.push(i);
                return neighbors;
            }  
        } else {
            aStarGetNeighbors = function(neighbors, current) {
                neighbors.length = 0;
                const x = current.x;
                const y = current.y;
                
                var i;
                i = aStarNewNode(x-1, y  ); if (i != undefined) neighbors.push(i);
                i = aStarNewNode(x+1, y  ); if (i != undefined) neighbors.push(i);
                i = aStarNewNode(x  , y+1); if (i != undefined) neighbors.push(i);
                i = aStarNewNode(x  , y-1); if (i != undefined) neighbors.push(i);
                return neighbors;
            }         
        }
  
    
    
        const q = bfs_q;
        q.length = 0;
        
        const visited = {};
        

            
        if (startX == goalX && startY == goalY) return store.createEmpty();
        var qIter = 0;
        const neighbors = [];
        const start = posToID(startX, startY);
        const goal = posToID(goalX, goalY);
        visited[start.id] = start;
        q.push(start);
        
        while(qIter < q.length) {
            const v = q[qIter];
            qIter +=1;


            if (isIDEqual(v, goal)) {
                // build path
                var a = v;
                var last;
                const returnOut = [];
                for(;;) {
                    const aValueX = store.createNumber(a.x);
                    returnOut.push(aValueX);

                    const aValueY = store.createNumber(a.y);
                    returnOut.push(aValueY);
                    
                    if (isIDEqual(visited[a.id], start)) {
                        return store.createObjectArray(returnOut);
                    }                    
                    
                    a = visited[a.id];
                }
            }
            aStarGetNeighbors(neighbors, v)
            for(var i = 0; i < neighbors.length; ++i) {
                const w = neighbors[i];
                if (visited[w.id]) continue;
                
                visited[w.id] = v; // parent
                q.push(w);
            }
        }
        
        return store.createEmpty();
    });

//////////////////////////////////////////




      
    
    var loadedCount = 0;
    var task = setInterval(function() {
        if (matteListIndex != matteList.length) {             
            const mod = matteList[matteListIndex++]; 
            
            if (mod.search('mods/') == 0) {
                const endBits = mod.substring(5);
                const endLen = endBits.search('/');
                const modPath = 'mods/'+endBits.substring(0, endLen);
                
                console.log('MOD: ' + modPath);
                modListSrc[modPath] = true;
            }
            
            readBinary(mod, function(data) {
                console.log('Loading ' + mod);
                mattePreloadedBytecode[mod] = data;
                
                loadedCount++;
            });
        } 
        
        if (loadedCount == matteList.length) {
            clearInterval(task);
            matte.import('main.external.mt');
        }
    });

})();

