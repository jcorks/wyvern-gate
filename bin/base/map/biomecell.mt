/*
  Wyvern Gate, a procedural, console-based RPG
  Copyright (C) 2023, Johnathan Corkery (jcorkery@umich.edu)

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see <https://www.gnu.org/licenses/>.
*/
@:class = import(module:'Matte.Core.Class');
@:Database = import(module:'core/data/database.mt');
@:databaseItemMutatorClass = import(module:'core/data/databaseitemmutatorclass.mt');
@:Field = import(module:'base/map/field.mt');
@:Map = import(module:'core/map.mt');

@:TRAIT = {
  // When present, the biome is "unwalkable" and obstructs 
  // walking. This is also used to avoid placement of certain biomes
  IS_BLOCKING : 1
}


@:reset :: {

BiomeCell.newEntry(
  data : {
    id: 'base:none',
    overworldSymbol: ' ',
    traits : 0,
    events : {}
  }
)



BiomeCell.newEntry(
  data : {
    id: 'base:cliff',
    overworldSymbol: '_',
    traits : 0,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:none = map.addScenerySymbol(:' ');
        @:grass = map.addScenerySymbol(:',');
      
        @:flower = map.addScenerySymbol(:'y');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            if (initialScenery[iter] == empty)
              initialScenery[iter] = none; 
            if(Number.random() < 0.1)
              initialScenery[iter] = grass;
            if(Number.random() < 0.03)
              initialScenery[iter] = flower
          }      
        }
      },
      
      onNeighborCreated ::(neighborDirection, neighborCell, x, y, island, initialScenery, initialSettings) {

        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:grass = map.addScenerySymbol(:',');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {


            when(Number.random() < 0.003)
              initialScenery[x + y*Map.CHUNK_SIZE] = grass
          }      
        }
      },
      
      onDayStart ::(cell) {
      
      }
    }
  }
);



BiomeCell.newEntry(
  data : {
    id: 'base:plains',
    overworldSymbol: ' ',
    traits : 0,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:none = map.addScenerySymbol(:' ');
        @:grass = map.addScenerySymbol(:',');
        @:flower = map.addScenerySymbol(:'y');
      
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            if (initialScenery[iter] == empty)
              initialScenery[iter] = none; 
            if(Number.random() < 0.1)
              initialScenery[iter] = grass; 
            if(Number.random() < 0.03)
              initialScenery[iter] = flower
          }      
        }


      },
      
      onNeighborCreated ::(neighborDirection, neighborCell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:grass = map.addScenerySymbol(:',');
        @:none = map.addScenerySymbol(:' ');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            if (initialScenery[iter] == empty)
              initialScenery[iter] = none; 


            when(Number.random() < 0.003)
              initialScenery[iter] = grass
          }      
        }
      },
      
      onDayStart ::(cell) {
      
      }
    }
  }
);


BiomeCell.newEntry(
  data : {
    id: 'base:road-horizontal',
    overworldSymbol: '─',
    traits : 0,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:grass = map.addScenerySymbol(:' ');
        @:none = map.addScenerySymbol(:' ');

        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            if (initialScenery[iter] == empty)
              initialScenery[iter] = none; 
            when(Number.random() < 0.9 || initialSettings[iter]) ::<= {
 
              initialScenery[iter] = grass
              initialSettings[iter] = false;
            }
          }      
        }
      }

    }
  }
);

BiomeCell.newEntry(
  data : {
    id: 'base:clearing',
    overworldSymbol: '`',
    traits : 0,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:none = map.addScenerySymbol(:' ');
        breakpoint()

        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            //if (initialScenery[iter] == empty)
            initialScenery[iter] = none; 
            initialSettings[iter] = 0;
          }      
        }
      }

    }
  }
);

BiomeCell.newEntry(
  data : {
    id: 'base:road-vertical',
    overworldSymbol: '│',
    traits : 0,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:grass = map.addScenerySymbol(:' ');
        @:none = map.addScenerySymbol(:' ');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            if (initialScenery[iter] == empty)
              initialScenery[iter] = none; 
            when(Number.random() < 0.9 || initialSettings[x+ y*Map.CHUNK_SIZE]) ::<= {
              initialScenery[iter] = grass
              initialSettings[iter] = 0;
            }
          }      
        }

      }
    }
  }
);

  
BiomeCell.newEntry(
  data : {
    id: 'base:forest',
    overworldSymbol: '╿',
    traits : TRAIT.IS_BLOCKING,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:tree = map.addScenerySymbol(:'╿');
        @:flower = map.addScenerySymbol(:'y');
      
        @:none = map.addScenerySymbol(:' ');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            if (initialScenery[iter] == empty)
              initialScenery[iter] = none; 


            if (Number.random() < 0.6) ::<={
              initialScenery[iter] = tree
            }

            if (Number.random() < 0.3) ::<= {
              initialScenery[iter] = flower
            }
            
            if (Number.random() > 0.5)
              initialSettings[iter] = true            

          }      
        }
      },
      
      onNeighborCreated ::(neighborDirection, neighborCell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:tree = map.addScenerySymbol(:'╿');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {


            when(Number.random() < 0.1) ::<= {
              initialScenery[x + y*Map.CHUNK_SIZE] = tree;
            }
          }      
        }
      }
    }
  }
);

BiomeCell.newEntry(
  data : {
    id: 'base:wildflower',
    overworldSymbol: '.',
    traits : 0,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:grass = map.addScenerySymbol(:'.');
        @:flower = map.addScenerySymbol(:':');
      
        @:none = map.addScenerySymbol(:' ');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            if (initialScenery[iter] == empty)
              initialScenery[iter] = none; 



            if (Number.random() < 0.3)
              initialScenery[iter] = grass

            if (Number.random() < 0.1)
              initialScenery[iter] = flower

          }      
        }


      },
      
      onNeighborCreated ::(neighborDirection, neighborCell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:grass = map.addScenerySymbol(:'.');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {

            when(Number.random() < 0.08) ::<= {
              initialScenery[x + y*Map.CHUNK_SIZE] = grass
            }
          }      
        }
      }
    }
  }
)



BiomeCell.newEntry(
  data : {
    id: 'base:mountains',
    overworldSymbol: '^',
    traits : TRAIT.IS_BLOCKING,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:grass = map.addScenerySymbol(:'^');
      
        @:none = map.addScenerySymbol(:' ');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            initialScenery[iter] = grass
            initialSettings[iter] = Number.random() > 0.5;
          }      
        }


      },
      
      onNeighborCreated ::(neighborDirection, neighborCell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:grass = map.addScenerySymbol(:'^');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {


            when(Number.random() < 0.3) ::<= {
              initialScenery[x + y*Map.CHUNK_SIZE] = grass
            }
          }      
        }
      }
    }
  }
)


BiomeCell.newEntry(
  data : {
    id: 'base:thick-forest',
    overworldSymbol: 'Y',
    traits : TRAIT.IS_BLOCKING,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:tree = map.addScenerySymbol(:'Y');
        @:flower = map.addScenerySymbol(:',');
      
        @:none = map.addScenerySymbol(:' ');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            @:iter = x + y*Map.CHUNK_SIZE
            if (initialScenery[iter] == empty)
              initialScenery[iter] = none; 



            if (Number.random() < 0.6) ::<={
              initialScenery[iter] = tree
            }


            if(Number.random() < 0.3) ::<={
              initialScenery[iter] = flower
            }
            
            initialSettings[iter] = Number.random() > 0.5;

          }      
        }

      
 
      },
      
      onNeighborCreated ::(neighborDirection, neighborCell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:tree = map.addScenerySymbol(:'Y');
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {


            when(Number.random() < 0.1) ::<= {
              initialScenery[x + y*Map.CHUNK_SIZE] = tree
            }
          }      
        }
      }
    }
  }
);



BiomeCell.newEntry(
  data : {
    id: 'base:sky-1',
    overworldSymbol: '▓',
    traits : TRAIT.IS_BLOCKING,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:tree = map.addScenerySymbol(:'▓');
        
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            initialScenery[x + y*Map.CHUNK_SIZE] = tree;
            initialSettings[x + y*Map.CHUNK_SIZE] = true;
          }
        }
      }
    }
  }
);

BiomeCell.newEntry(
  data : {
    id: 'base:sky-2',
    overworldSymbol: '▒',
    traits : TRAIT.IS_BLOCKING,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:tree = map.addScenerySymbol(:'▒');
        
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            initialScenery[x + y*Map.CHUNK_SIZE] = tree;
            initialSettings[x + y*Map.CHUNK_SIZE] = true;
          }
        }
      }
    }
  }
);

BiomeCell.newEntry(
  data : {
    id: 'base:sky-3',
    overworldSymbol: '░',
    traits : TRAIT.IS_BLOCKING,
    events : {
      onCreate ::(cell, x, y, island, initialScenery, initialSettings) {
        @:midmapX = x * Map.CHUNK_SIZE;
        @:midmapY = y * Map.CHUNK_SIZE;
        @:map = island.midmap.map;
        @:tree = map.addScenerySymbol(:'░');
        
        for(0, Map.CHUNK_SIZE) ::(y) {
          for(0, Map.CHUNK_SIZE) ::(x) {
            initialScenery[x + y*Map.CHUNK_SIZE] = tree;
            initialSettings[x + y*Map.CHUNK_SIZE] = true;
          }
        }
      }
    }
  }
);

}

@:DIRECTION = {
  N :  0,
  NE : 1,
  E :  2,
  SE : 3,
  S :  4,
  SW : 5,
  W :  6,
  NW : 7,
}

@:BiomeCell = Database.new(
  name : 'Wyvern.BiomeCell',
  
  statics : {
    DIRECTION : {get ::<- DIRECTION},
    TRAIT : {get ::<- TRAIT},

    activate ::(island, x, y) {
      @:xmidmap = x * Map.CHUNK_SIZE;
      @:ymidmap = y * Map.CHUNK_SIZE;
      @:base = island.getBiomeCellType(x, y);
      when(base == empty) empty;
      
      @:initialScenery = [];
      @:initialSettings = [];
      @:space = island.midmap.map.addScenerySymbol(:''+(x%10));
      initialScenery->setSize(:Map.CHUNK_SIZE**2);
      initialSettings->setSize(:Map.CHUNK_SIZE**2);
      


      

      

      @:dirs = [
        [x-1, y-1, DIRECTION.SE],
        [x  , y-1, DIRECTION.S],
        [x+1, y-1, DIRECTION.SW],

        [x-1, y, DIRECTION.E],
        [x+1, y, DIRECTION.W],

        [x-1, y+1, DIRECTION.NE],
        [x  , y+1, DIRECTION.N],
        [x+1, y+1, DIRECTION.NW],


      ]
      
      foreach(dirs) ::(k, data) {
        @:base = island.getBiomeCellType(x:data[0], y:data[1]);
        when(base == empty) empty;
        if (base.events.onNeighborCreated)
          base.events.onNeighborCreated(
            neighborDirection : data[2],
            neighborCell : base,
            x,
            y,
            island,
            initialScenery,
            initialSettings
          )
        
      }
      
      
      if (base.events.onCreate) {
        base.events.onCreate(
          cell: base,
          x,
          y,
          island,
          initialScenery,
          initialSettings
        )

        island.midmap.map.setSceneryRectangle(
          x: xmidmap,
          y: ymidmap,
          data : initialScenery,
          wall : initialSettings,
          dataWidth : Map.CHUNK_SIZE,
          dataHeight : Map.CHUNK_SIZE
        );
      } else {
        for(0, Map.CHUNK_SIZE**2) ::(i) {
          initialSettings[i] = 0;
          initialScenery[i] = space;
        }      
      }


    }
  },


  attributes : {
    id : String,
    // Symbol used when represented in the overworld
    overworldSymbol: String,

    traits : Number,
    events : Object
      // Function called when creating the biome
      // Arguments:
      //   cell (self)
      //   midmap,
      //   island
      //onCreate : Function,
      
      // Function called when a neighboring cell is created.
      // These are called on neighboring cells BEFORE the onCreate 
      // function of the cell being created. This helps 
      // Arguments:
      //   neighborDirection
      //   neighborCell
      //   midmap
      //onNeighborCreated : Function,
      
      // Called when the biome cell is loaded for the first time or 
      // its been a day since the cell was last loaded
      //onDayStart : Function
    
  },
  reset
);






return BiomeCell;
