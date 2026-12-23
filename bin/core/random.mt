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

@:hex = [
  '0', '1', '2', '3', '4', '5',
  '6', '7', '8', '9', 'a', 'b',
  'c', 'd', 'e', 'f'
]






return class(
  name : 'Wyvern.random',
  
  define:::(this) {
    @frozen = false;
    /*
    // This example implements a version of the TT800 Random Number Generator 
    // published by Makoto Matsumoto in 1996.
    //
    // Theres some concern with whether this is "random enough" so its being retired
    @:tt800 = ::<= {
      @:SEED_COUNT = 25;
      @:END = 7;
      
      
      @state = [];
      @index = 0;
      @a = [0x0, 0x8ebfd028];
      
      @:interface = {
        // initializes the state of the RNG with 
        // default a seed state as recommended by 
        // the original publication.
        init ::{
          index = 0;
          state = [
            0x30b72d97,
            0x2027d4ad,
            0x3631a263,
            0xf8a3dcaa,
            0x402417b9,

            0xd437b359,
            0x0b33c134,
            0xdd185f38,
            0x0c991509,
            0x00a04c8d,

            0x773ff5fb,
            0xba19cf6b,
            0x1f17cc9e,
            0xebaddf26,
            0xe69ecd9a,

            0x92c4a6dc,
            0xb8150e72,
            0xf0e1e969,
            0x9dfc6d1e,
            0xbce24d44,

            0x233375ae,
            0xdc159ae4,
            0x9757ea4c,
            0xe2282e2b,
            0xe9585859      
          ];
        },
        
        // Returns the next rng number 0 through 1
        next::{
          when (frozen)
            Number.random()
            
          if (index == SEED_COUNT) ::<= {
            interface.twist();
          }
          @i = index;
          index += 1;
          
          @out = state[i];
          out ^= (out << 7)  & 0x2b5b2500;
          out ^= (out << 15) & 0xdb8b0000;
          out ^= (out >> 16);
          
          // binary ops work with two-s complement 32-bit integers
          // So out at this point is from -0xffffffff to 0xffffffff; 
          return out->abs / (0xffffffff/2 + 1);
        },
        
        // reorients the RNG
        twist ::{
          for(0, (SEED_COUNT - END))::(i) {
            state[i] = (state[i+END]) ^
                   (state[i] >> 1) ^
                   (a[state[i]->abs%2]);
          }
          
          for(SEED_COUNT - END, SEED_COUNT)::(i) {
            state[i] = (state[i + (END - SEED_COUNT)]) ^
                   (state[i] >> 1) ^
                   (a[state[i]->abs%2]);
          }
          
          index = 0;
        },
        
        save :: {
          return {
            a : [...a],
            state : [...state],
            index : index
          }
        },
        
        load ::(value) {
          a = value.a;
          state = value.state;
          index = value.index;
        },
        
        // seeds the RNG with a string.
        seed::(string) {
          interface.init();
          @offset = 0;
          @sum = 0;
          for(0, string->length)::(i) {
            offset = (offset + (string->charCodeAt(index:i) << (2*(i%8)))) % 0xffffffff;     
            sum += string->charCodeAt(index:i);
          }
          
          for(0, state->keycount)::(ind) {      
            state[ind] += offset;
          }
          
          for(0, sum) ::(i) {
            interface.next();
          }
        }
      }
      
      return interface;
    }
    
    // use normal rng to seed the regular rng
    tt800.init();
    tt800.seed(string:'' + Number.random() + '' + Number.random() + '' + Number.random());
    */
    
    
    // the classic, the champion: mersenne twister
    @:mt = ::<= {
      @:n = 624
      @:m = 397
      @:w = 32;
      @:r = 31;
      @:UMASK = (0xffffffff << r)
      @:LMASK = (0xffffffff >> (w - r))
      @:a = 0x9908b0df;
      @:u = 11;
      @:s = 7
      @:t = 15
      @:l = 18;
      @:b = 0x9d2c5680
      @:c = 0xefc60000
      @:f = 1812433253
      
      @array;
      @index;
      
      
      return {
        init::(string => String) {
          array = [];
          index = 0;
          @offset = 0;
          @seed = 0;
          for(0, string->length)::(i) {
            offset = (offset + (string->charCodeAt(index:i) << (2*(i%8)))) % 0xffffffff;     
            seed += string->charCodeAt(index:i);
          }
          
        
          array[0] = seed;
          for(1, n) ::(i) {
            seed = (f * (seed ^ (seed >> (w-2))) + i) % 0xffffffff;
            array[i] = seed;
          }
        },
        
        next ::{
          when (frozen)
            Number.random()
          
          @k = index;
          @j = k - (n-1);
          if (j < 0) 
            j += n

          @x = ((array[k] & UMASK) | (array[j] & LMASK))
          
          @xA = (x >> 1) & 0xffffffff;
          if (x & 0x00000001) 
            xA ^= a;
          
          j = k - (n-m);
          if (j < 0) 
            j += n;
          
          x = array[j] ^ xA;
          array[k] = x;
          k += 1
          
          if (k >= n) k = 0;               // modulo n circular indexing
          index = k;
          
          @y = x ^ ((x >> u)%0xffffffff);       // tempering 
          y = y ^ ((y << s) & b);
          y = y ^ ((y << t) & c);
          return (y ^ ((y >> l) % 0xffffffff)) / 0xffffffff;
        },
        
        save ::<- {
          array : array,
          index : index
        },
        
        load ::(data) {
          // carry over from tt800. discard
          when (data.a != empty)
            mt.init(:'' + data.state[0]);
        
          array = [...data.array]
          index = data.index
        }
      }
    }

    mt.init(string:'' + Number.random() + '' + Number.random() + '' + Number.random());

    @:QuotaType = Object.newType(name:'Wyvern.Random.Quota');
    @:Quota = {
      type : QuotaType,
      // Creates a Random Quota object. This is used to consistently 
      // generate dynamic lists of items (usually IDs) based on 
      // generally-used criteria. 
      //
      // NOTE: only a subset of these parameters will be used at a given 
      // time, as many of them approach the same concepts but with different 
      // options. Generating random quotas with conflicting parameters 
      // will throw an error though, so try not to worry too much
      //
      // NOTE2: Repeats are inherently allowed unless specified otherwise.
      //        see uniqueFill or the onlyOne property in the `possible` list.
      //
      // min => Number : Minimum objects to include in the quota list. 
      //                 Cannot be used if counts is non-empty

      // max => Number : Maximum objects to include in the quota list. 
      //                 Cannot be used if counts is non-empty.
      //                 If the properties specified would result in a count 
      //                 larger than max, the output is shrunk to max max.

      // quotas => Object : An array of Numbers. When generating a quota list, a random value is picked from this list 
      //                    representing the number of items in the quota list. Throws an error if this is non-empty 
      //                    and min/max is non-empty. If the properties specified would 
      //                    result in a count larger than the select count, the output 
      //                    is shrunk.

      // required => Object : An array of items. When present, these are ALWAYS included first. If neither
      //                      min/max nor quotas are specified, but this is, this is 
      //                      returned as the generated list. A chosen quota may truncate this list
      //                      if its smaller than the required list.
      
      // possible => Object : An array of weighted items 
      //                      {item: quota-data-here, rarity: Number, onlyOne: Boolean}. 
      //                      random.pickArrayItem() will be used to select from this list
      //                      if it is present. Cannot be specified with overrideFill.
      //                      If `possible` is not present, the fillMissing parameter 
      //                      in generateListFromRandomQuota() (or overrideFill, see overrideFill) 
      //                      will generate the remaining items. 
      //
      //                      rarity  : The relative rarity of the item. See random.pickArrayItemWeighted
      //                      onlyOne : Optional boolean. When true, emulates the uniqueFill parameter,
      //                                but only for that parameter.
      
      // overrideFill => Function : A function (returns an item, takes nothing) 
      //                            When `possible` is empty, this function returns 
      //                            the remaining items needed to fill the quota.
      //                            Note that this overrides fillMissing if present.

      // uniqueFill => Boolean : Whether filling from overrideFill, possible, or 
      //                         fillMissing, they should only allow one of each kind of entry.
      //                         Note that this can distort the weighted random entries 
      //                         when pulling from `possible`
      create ::(min, max, quotas, required, possible, overrideFill, uniqueFill) {        
        // check errors.
        if (min == empty && max != empty ||
            min != empty && max == empty)
          error(:'min or max was specified without the other! Both need to be present to be used.')
        else if (min != empty && max != empty) {
          min => Number
          max => Number
          
          if (required != empty && required->size > max)
            error(:'Max size specified, but required list is greater than max size!');
        }
        
           
        if (quotas != empty && (max != empty)) 
          error(:'min and max were specified, but so was quotas! Only one at a time can be used')
        else if (quotas != empty)
          quotas => Object
          
        

        if (possible != empty) {
          possible => Object 
          if (possible->size == 0)
            error(:'possible was specified, but is of size 0!');
        }
          
        if (possible != empty && overrideFill != empty)
          error(:'overrideFill cant be specified if possible is specified!');
          
        @:o = Object.instantiate(:QuotaType);
        o.min = min;
        o.max = max;
        o.quotas = quotas 
        o.required = required
        o.possible = possible 
        o.overrideFill = overrideFill;
        o.uniqueFill = if (uniqueFill == empty) false else uniqueFill;
        return o;
      },

      type : QuotaType,
      
      // given a random quota, generates a list. See RandomQuota.create() 
      // fillMissing is an optional parameter that will fill the remaining items 
      // if the output list is smaller than the required size generated for  
      // the quota. NOTE: overrideFill supercedes fillMissing.
      //
      // If the output list is an insufficient size, an error is thrown.
      generateList::(
        quota => QuotaType,
        fillMissing,
        uniqueFill
      ) {
        
        @size = if (quota.min != empty) 
          this.integer(from:quota.min, to:quota.max)
        else if (quota.quotas != empty)
          this.pickArrayItem(:quota.quotas)
        else if (quota.required != empty)
          quota.required->size 
        else
          0

        when(size == 0) [];
        
        @:list = 
          if (quota.required != empty)
            [...quota.required]
          else 
            [] 
        
        if (quota.possible != empty) {
          @:possible = [...quota.possible]
          
          for(list->size, size) ::(i) {
            @:pick = this.pickArrayItemWeighted(:possible);
            list->push(:pick.value);
            if (quota.uniqueFill || pick.onlyOne == true) {
              possible->remove(key:possible->findIndex(:pick));
            }
          }
        } else {
          if (quota.overrideFill)
            fillMissing = quota.overrideFill


          if (fillMissing != empty) {
            for(list->size, size) ::(i) {
              list->push(:fillMissing());
            }        
          }
        }
        
        if (list->size < size)
          error(:'Insufficient settings to fill quota request! Check your possible vs overrideFill vs fillMissing settings.');
        
        if (list->size > size)
          list->setSize(:size);
        return list;
      }
    }


  
    this.interface = {
      seed ::(string) {
        mt.init(:string);
      },
      
      Quota : {
        get ::<- Quota
      },
    
      integer::(from, to) {
        return from + (mt.next() * ((to+1)-from))->floor;
      },
      
      seedRandom::() {
        mt.init(string:'' + Number.random() + '' + Number.random() + '' + Number.random());
      },
      
      number :: <- mt.next(),
      
      save :: {
        return mt.save();
      },
      
      load ::(state) {
        mt.load(:state);
      },
      
      float:: {
        return mt.next();
      },
      
      range::(from, to) {
        return from + (mt.next() * ((to+1)-from));
      },
    
      pickArrayItem::(list) {
        return list[this.integer(from:0, to:list->keycount-1)];
      },
      
      removeArrayItem::(list) {
        @:index = this.integer(from:0, to:list->keycount-1);
        @:out = list[index];
        list->remove(key:index);
        return out;
      },

      pickTableItem::(table) {
        return table[this.pickArrayItem(list:table->keys)];
      },
      
      uuid :: {
        @:makeChunk ::(len) {
          @out = '';
          for(0, len) ::(i) {
            out = out + hex[this.integer(from:0, to:15)];
          }
          return out;
        }
        
        return makeChunk(:8)+'-'+makeChunk(:4)+'-4'+makeChunk(:3)+'-'+makeChunk(:4)+'-'+makeChunk(:12);
      },
      
      scrambled::(list) {
        @:input = [...list];
        @:output = [];
        for(0, list->size) ::(i) {
          @:index = this.integer(from:0, to:input->keycount-1);
          @:next = input[index];
          output->push(value:next);
          input->remove(key:index);
        }
        return output;
      },
      
      freeze ::<- frozen = true,
      thaw ::<- frozen = false,
      
      flipCoin:: <- mt.next() < 0.5,
      
      try::(percentSuccess) <- mt.next() < percentSuccess / 100,
      
      pickArrayItemWeighted::(list) {
        @:weightTable = [];
        @totalWeight = 0;
        foreach(list)::(index, item) {
          weightTable[index] = totalWeight;
          totalWeight += 1 / item.rarity;
        }
        weightTable[list->keycount] = totalWeight;
        
        @:which = mt.next()*totalWeight;

        return list[ 
          ::?{
            for(0, weightTable->keycount-1)::(index) {
              when(which > weightTable[index] &&
                 which < weightTable[index+1])
                send(message:index);
              
            }
            return list->keycount-1;
          } 
        ];
      }
      

    }
  }
).new();
