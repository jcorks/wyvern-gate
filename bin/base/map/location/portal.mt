@:LoadableClass = import(module:'core/data/loadableclass.mt');
@:Location = import(:'base/map/location.mt');
@:Field = import(:'base/map/field.mt');
// Helper class for Locations that controls
// portal mechanics.
@:Portal = LoadableClass.create(
  name: 'Wyvern.Portal',
  items : {
    // list of chain items or empty.
    chainItems : empty,
    
    // cached linked portal id, used for identifying 
    // a corresponding portal.
    linkedPortalID : '',
        
    destinationWorldID: -1,
    
    // whether this was created by a use() [the initiator] or a linkEnd() [the reactor]
    isPortalExit : false,

    // ID of the field database item to link to
    id : '',
    
    // If this portal is a proxy, this is the location worldID of the 
    // portal its a proxy for.
    proxyTarget : -1,
    
    // Stored field. This is for permanent storage for fields created 
    // by the portal. For all non-landmark fields, this is usually the only 
    // way to reach it. Only stored by the non-proxy root.
    field : empty,
    
    // World ID of the field.
    fieldID : -1,
    
    // Whether the field should be stored and owned
    ownField : false,
    
    overrideDestination : false,
    destinationX : 0,
    destinationY : 0
    
  },
  define::(this, state) {
    @location;
    
    
      
    @:setupField :: {
      @:world = import(module:'base/world.mt');
      @:island = location.field.island;
      @:field = world.island.findField(:state.fieldID);
      if (field == empty)
        error(:'Target field should never be empty while setting up');

      field.loadContent();
      
      // now find corresponding linkedPortalID
      @:targetPortal = ::? {
        if (state.linkedPortalID == empty || state.linkedPortalID->type != String)
          error(:'portal.id must be present to identify which portal location within the target the party should teleport to when teleporting.');


        foreach(field.locations->filter(::(value) <- value.portal != empty)) ::(i, locationIter) {
          if (locationIter.portal.id == state.linkedPortalID)
            send(:locationIter);
        }
      }
      
      when(targetPortal == empty)
        error(:'Portal field creation encountered an error: target portal in created field could not be found. this locations portal.id must match one within the newly created field that this portal created.')
      

      state.destinationWorldID = targetPortal.worldID;
      
      targetPortal.portal.destinationFieldDatabaseID = location.field.base.id;
      targetPortal.portal.linkEnd(
        locationWorldID : location.worldID
      )
    }          
    
    @:ensureFieldExists ::{
      if (state.fieldID == -1) {
        // cached, lazily loaded
        when (state.destinationWorldID > -1) ::<= {
          state.fieldID = location.field.island.findLocation(:state.destinationWorldID).field.worldID
        }
      
        if (state.id == '')
          error(:'This portal requested field creation, but has no destinationFieldDatabaseID set.');
      

        // creator holds it.      
        @:field = Field.new(
          data : location.data.data,
          base : Field.database.find(:state.id)
        );  
        state.fieldID = field.worldID;
      }
      @:world = import(module:'base/world.mt');
      if (state.ownField)
        state.field = world.island.findField(:state.fieldID);        

    }
    
  
    this.interface = {
      initialize ::(parent) {
        location = parent;
      },
      
      // parent -> location that owns this portal 
      // fieldID -> field database id for the id to create
      defaultLoad ::(parent, fieldID, linkedPortalID) {
        location = parent; 
        if (fieldID) state.id = fieldID;
        if (linkedPortalID) state.linkedPortalID = linkedPortalID;
        //breakpoint();
        
      },

      // adds a location to trigger portal resolving 
      // once it is done for this location.
      // This makes it so that the "other" portal 
      // will point to the same field as this portal
      addProxy::(other => Location.type) {
        if (other.hasPortal == false)
          error(:'This is only relevant for base:portal locations');
        when (other.portal.proxyTarget != -1 && other.portal.proxyTarget != this.location.worldID)
          error(:'This portal is already chained with a different portal!');

        other.portal.proxyTarget = location.worldID;
        if (state.chainItems == empty)
          state.chainItems = [];
          
        state.chainItems->push(:other.worldID);
      },
      
      
      // The location tethered to this portal (the endpoint of the portal)
      // It can be "retethered" by setting this value to either a valid world ID 
      // or -1, which will reissue a new field and destination. Note that the linkedPortalID 
      // needs to still exist properly.
      destinationWorldID :{
        get ::<-  state.destinationWorldID,
        set ::(value) <- state.destinationWorldID = value
      },
      
      destinationFieldDatabaseID : {
        get ::<- state.id,
        set ::(value) <- state.id = value
      },
      
      // The "id" of the tag that is used to tether it.
      // An arbitrary string that must match between the portal 
      // and its endpoint
      id : {
        get ::<- state.linkedPortalID,
        set ::(value) <- state.linkedPortalID = value
      },
      

      // while naturally done when use() is used, this will completely load 
      // the content of the destination field (populating the endpoint)
      // This is very expensive, so its usually done inbetween screen loading
      loadField ::{
        @:world = import(module:'base/world.mt');
        when(state.proxyTarget != -1)
          world.island.findLocation(:state.proxyTarget).portal.loadField();
          
        @:field = world.island.findField(:state.fieldID);
        ensureFieldExists()
        field.loadContent();
        if (state.destinationWorldID == -1 || world.island.findLocation(:state.destinationWorldID) == empty) ::<= {
          if (state.chainItems != empty) ::<= {
            foreach(state.chainItems) ::(k, v) {
              @:loc = location.field.island.findLocation(:v);
              loc.portal.linkChain(:field);
            }
          }
          setupField();
        }
      },

      use ::(skipAnimation, startAnimationRenderable, onLoad, onReady, onPreload) {
        @:world = import(module:'base/world.mt');
        when(state.proxyTarget != -1)
          world.island.findLocation(:state.proxyTarget).portal.use(
            skipAnimation,
            onLoad,
            onReady
          );
      
        @:Field = import(module:'base/map/field.mt');
        ensureFieldExists()
    
        @:currentField = world.field
        
        @:field = world.island.findField(:state.fieldID);
        when(field.visit() == false) empty;
        field.travel(
          startAnimationRenderable : 
            if (startAnimationRenderable != empty) 
              startAnimationRenderable 
            else if (currentField)          
              currentField.map,
          skipAnimation, 
          onLoad ::(field) { 
            this.loadField();
            
            if (onPreload) onPreload();
          
            // find referred to field
            @:target = ::? {  
            
              @:island = location.field.island; 
              foreach([...island.fields, island.midmap]) ::(k, field) {
                foreach(field.locations) ::(k, loc) {
                  when(loc == location) empty;
                  if (location.portal.destinationWorldID == loc.worldID)
                    send(:loc);
                }
              }
            }
            
            when(target == empty)
              error(:'Portal\'s target could not be found.');        

            @:pos = target.portal.destinationPosition;
            target.field.map.setPointer(
              x : pos.x,
              y : pos.y
            )
                        
            if (onLoad) onLoad();
            

          },
          onReady
        )      
      },
      
      
      field : {
        get :: {
          @:world = import(module:'base/world.mt');
          when(state.proxyTarget != -1)
            world.island.findLocation(:state.proxyTarget).portal.field;
            
          ensureFieldExists();
          return world.island.findField(:state.fieldID);
        }
      },

      ownField : {
        set ::(value) {
          @:world = import(module:'base/world.mt');
          when(state.proxyTarget != -1)
            world.island.findLocation(:state.proxyTarget).portal.ownField = value;
          state.ownField = value
        }
      },
      
      
      
      // When using a portal and this is used on the desination portal 
      // or its proxies, use() will put the player in the position set here. 
      // If not set, the destination position is simply the position of 
      // the portal.
      setDestinationPosition ::(x, y) {
        state.destinationX = x;
        state.destinationY = y;
        state.overrideDestination = true;
      },
      
      destinationPosition : {
        get ::{
          when(state.overrideDestination == false)
            location.field.getLocationPositions(:location)[0];
            
          return {
            x : state.destinationX,
            y : state.destinationY
          }
        }
      },      
      
      
      // non-stable private use 
      
      linkEnd ::(locationWorldID) {
        state.isPortalExit = true;
        @:loc = location.field.island.findLocation(:locationWorldID);
        if (loc == empty)
          error(:'linkEnd() received a worldID for a location that either doesnt exist or is not within the island.');
        state.fieldID = loc.field.worldID;
        state.destinationWorldID = locationWorldID
      },

      linkChain ::(field) {
        state.fieldID = field.worldID;
        setupField();
      },
      
      proxyTarget : {
        set ::(value) <- state.proxyTarget = value,
        get :: <- state.proxyTarget
      }
    }
  }
)

return Portal;

