@:databaseItemMutatorClass = import(module:'core/data/databaseitemmutatorclass.mt');
@:world = import(module:'base/world.mt');
@:Database = import(module:'core/data/database.mt');
@:NameGen = import(module:'base/namegen.mt');
@:random = import(module:'core/random.mt');


@:reset ::{
Landmark.database.newEntry(
  data : {
    name : 'Town',
    id: 'base:town',
    legendName : 'Town',
    fieldID : 'base:town',
    symbol: '#',
    blueprint : import(:'assets/maps/landmarks/town.json'),
    events : {
    
    }
  }
);

Landmark.database.newEntry(
  data : {
    name : 'Home Town',
    id: 'base:town-start',
    legendName : 'Home Town',
    fieldID : 'base:town-start',
    symbol: '#',
    blueprint : import(:'assets/maps/landmarks/town.json'),
    events : {
    
    }
  }
);

Landmark.database.newEntry(
  data : {
    name : '',
    id: 'base:none',
    legendName : '',
    fieldID : 'base:town-start',
    symbol: '#',
    blueprint : import(:'assets/maps/landmarks/town.json'),
    events : {
    
    }
  }
);

Landmark.database.newEntry(
  data : {
    name : 'City',
    id: 'base:city',
    legendName : 'City',
    fieldID : 'base:city',
    symbol: '|',
    blueprint : import(:'assets/maps/landmarks/town.json'),
    events : {
    
    }
  }
);


Landmark.database.newEntry(
  data : {
    name : 'Mine',
    id: 'base:mine',
    legendName : 'Mine',
    fieldID : 'base:mine',
    symbol: 'O',
    blueprint : import(:'assets/maps/landmarks/cave.json'),
    events : {
    
    }
  }
);


Landmark.database.newEntry(
  data : {
    name : 'Cave',
    id: 'base:cave',
    legendName : 'Cave',
    fieldID : 'base:cave-start',
    symbol: 'A',
    blueprint : import(:'assets/maps/landmarks/cave.json'),
    events : {
    
    }
  }
);


Landmark.database.newEntry(
  data : {
    name : 'Wyvern Gate',
    id: 'base:wyvern-gate',
    legendName : 'Wyvern Gate',
    fieldID : 'base:wyvern-gate',
    symbol: '@',
    blueprint : import(:'assets/maps/landmarks/cave.json'),
    events : {
      
    }
  }
);


Landmark.database.newEntry(
  data : {
    name : 'Mysterious Shrine',
    id: 'base:mysterious-shrine',
    legendName : 'Shrine',
    fieldID : 'base:mysterious-shrine',
    symbol: 'M',
    blueprint : import(:'assets/maps/landmarks/town.json'),
    events : {
      
    }
  }
);
Landmark.database.newEntry(
  data : {
    name : 'Lost Shrine',
    id: 'base:lost-shrine',
    legendName : 'Shrine',
    fieldID : 'base:lost-shrine',
    symbol: 'M',
    blueprint : import(:'assets/maps/landmarks/town.json'),
    events : {
      
    }
  }
);


Landmark.database.newEntry(
  data : {
    name : 'Village',
    id: 'base:village',
    legendName : 'Village',
    fieldID : 'base:village',
    symbol: '*',
    blueprint : import(:'assets/maps/landmarks/town.json'),
    events : {
    
    }
  }
);


Landmark.database.newEntry(
  data : {
    name : 'Villa',
    id: 'base:villa',
    legendName : 'Villa',
    fieldID : 'base:villa',
    symbol: '=',
    blueprint : import(:'assets/maps/landmarks/town.json'),
    events : {
    
    }
  }
);


Landmark.database.newEntry(
  data : {
    name : 'Forest Cave',
    id: 'base:forest-cave',
    legendName : 'Forest Cave',
    fieldID : 'base:forest-cave',
    symbol: 'Y',
    blueprint : import(:'assets/maps/landmarks/town.json'),
    events : {
    
    }
  }
);


}




@:getBlueprintBounds ::(pattern) {
  // this is centered, so we need to get the bounds 
  // to determine an origin + w/h
  @left;
  @top;
  @right;
  @bottom;
  foreach([
    ...pattern.scenery,
    ...pattern.walls,
    ...pattern.mapEvents,
    ...pattern.mapObjects
  ]) ::(k, v) {
    @:x = v[0];
    @:y = v[1];
    when (left == empty) ::<= {
      left = x;
      right = x+1;
      top = y;
      bottom = y+1;
    } 
    
    if (x < left) left = x;
    if (y < top)  top = y;
    if (x > right) right = x;
    if (y > bottom) bottom = y;
  }
  
  return {
    top : top,
    left : left,
    right : right,
    bottom : bottom,
    
    width : right - left,
    height : bottom - top
  }
}

@:makeBlueprint::(island, x, y, state, pattern) {
  @:base = state.base;
  @:Map = import(module:'core/map.mt');
  @:Location = import(module:'base/map/location.mt');

  @:field = island.midmap;
  @:map = island.midmap.map;

  @left = x - (state.bounds.width/2)->floor
  @top = y - (state.bounds.height/2)->floor

  foreach(pattern.scenery) ::(k, v) {
    @:next = v;
    
    map.setSceneryIndex(
      x : left + next[0],
      y : top + next[1],
      symbol : map.addScenerySymbol(:next[2])
    )
  }


  // now place everything
  foreach(pattern.walls) ::(k, v) {
    @:next = v;
    
    map.enableWall(
      x : left + next[0],
      y : top + next[1]
    )
  }

  foreach(pattern.mapEvents) ::(k, next) {
    island.midmap.addEvent(
      id : next[2],
      x : left + next[0],
      y : top + next[1]
    );
  }
  @portal;
  foreach(pattern.mapObjects) ::(k, v) {
    @:next = v;
    
    foreach(next[2]) ::(index, id) {
      @:data = pattern.objects[id];
      when (data.id == 'special:portal') ::<= {
        @:p = field.addPortal(
          x : left + next[0],
          y : top + next[1]
        );       
        p.portal.id = 'landmark-portal'
        p.portal.destinationFieldDatabaseID = state.base.fieldID
        when(portal == empty) ::<= {
          portal = p;
          p.portal.ownField = true; // ownership of the field.
          state.fieldID = portal.portal.field.worldID;
          state.portalID = p.worldID;
        }
        // makesit so both point to the same landmark field
        portal.portal.addProxy(:p);
      }
      
      @:location = Location.new(
        x : left + next[0],
        y : top + next[1],
        base : Location.database.find(:data.id),
        field,
        data: data.data
      );
      
      if (data.symbol != '')
        location.symbol = data.symbol
        
      match(data.haloMode) {
        (0): empty,
        (1): location.halo = true,
        (2): location.halo = false
      }
      field.addLocation(
        location,
        width: 1,
        height : 1
      );
    }
  }


  foreach(pattern.areas) ::(k, v) {
    @:next = v;
    map.addArea(:Map.Area.new(
      x : left + next[0],
      y : top + next[1],
      width: next[2],
      height: next[3]
    ));
  }
}



@:Landmark = databaseItemMutatorClass.create(
  name : 'Wyvern.Landmark',
  database : Database.new(
    name : 'Wyvern.Landmark.Base',
    reset,
    attributes : {
      name : String,
      id : String,
      symbol : String,
      legendName : String,
      // a (probably imported from JSON) object
      // that contains the usual map parameters from the 
      // map editor. The only special case is for the 
      // "special:portal" ID'd objects that will be 
      // used for the placement of portals and 
      // road linking.
      blueprint : Object,
      fieldID : String,
      
      // Known events:
      // onCreate
      events : Object,
    }
  ),
  items : {
    name : '',
    x : 0,
    y : 0,
    xIsland : 0,
    yIsland : 0,

    bounds : empty,
    data : empty,
    fieldID : -1,
    symbol : '',
    legendName : '',
    portalID : -1
  },
  
  define ::(this, state) {
    this.interface = {

      defaultLoad ::(parent, base) {
        state.base = base;
        state.data = {}
        state.name = base.name + ' of ' + NameGen.place();
        state.symbol = base.symbol;
        state.legendName = base.legendName
        base.emit(
          event:'onCreate',
          landmark: this
        );
      },
    
      place ::(island, x, y) {
        when(state.bounds != empty)
          error(:'This landmark was already placed!');
        @:Map = import(module:'core/map.mt');

        state.xIsland = (x / Map.CHUNK_SIZE)->floor;
        state.yIsland = (y / Map.CHUNK_SIZE)->floor;
        state.x = (x);
        state.y = (y);
        // first pick a random pattern 
        @:pattern = random.pickArrayItem(:state.base.blueprint.patterns->values)

        @:bounds = getBlueprintBounds(:pattern);
        bounds.top += y;
        bounds.bottom += y;
        bounds.left += x;
        bounds.right += x;
        
        // just forces loading o fthat area. please replace!
        for(bounds.left, bounds.right+1) ::(x) {
          for(bounds.top, bounds.bottom+1) ::(y) {
            island.midmap.map.unobscureAt(
              x, y
            )
          }
        }

        // modified bounds to represent the in-place position 
        state.bounds = bounds;
        // now the blueprint can be placed on top of the naturally-loaded area.
        makeBlueprint(
          island,
          pattern,
          x,
          y,
          state
        );




        state.base.emit(
          event:'onPlace',
          landmark : this,
          x,
          y
        );

      },
      // in island map units, not midmap
      x : {
        get ::<- state.xIsland, 
        set::(value) <- state.xIsland = value
      },      
      y : {
        get ::<- state.yIsland, 
        set::(value) <- state.yIsland = value
      },      
      bounds : {get ::<- {...state.bounds}},   
      data : {get ::<- state.data},
      field : {
        get ::{
          when(state.bounds == empty) empty;
          if (state.fieldID == -1)
            error(:'It seems that this landmark doesnt have a field that it points to. Usually landmarks contain a portal location in its blueprint that points to a field. In fact, this is always the case by design. Check existing landmarks to see how they specify a target field through portals. The portal is the one that owns the target field.');
          return world.island.findField(:state.fieldID);
        }
      },
      
      portalID : {
        get ::<- state.portalID
      },
      
      base : {
        get ::<- state.base
      },
      symbol : {
        get ::<- state.symbol,
        set ::(value) <- state.symbol = value
      },
      legendName : {
        get ::<- state.legendName,
        set ::(value) <- state.legendName = value
      },

    }
  }

);

return Landmark
