local manifest = {
  id = "com.thetextsmith.scripts.sf.gonemad_actions",
  name = "GoneMAD actions",
  author = "Ishe Chinyoka, The Textsmith",
  minApiVersion = 6,
  testedApiVersion = 6,
  apps = {
    "gonemad.gmmp"
  },
  permissions = {
    "speech",
    "input",
    "actions",
    "screen"
  },
  description = "Hides the Menu button of each item and puts its menu entries in the Actions menu.",
  version = "1",
  rules = {
    {
      match = {
        className = "ImageButton",
        contentDescription = "Menu"
      },
      hide = true
    },
    {
      match = {
        className = "FrameLayout",
        clickable = true,
        has = {
          className = "ImageButton",
          contentDescription = "Menu"
        },
        hasDepth = 1
      },
      group = true,
      actions = {
        {
          title = "Play",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Play"
              },
              where = "screen"
            }
          }
        },
        {
          title = "Play Next",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Play Next"
              },
              where = "screen"
            }
          }
        },
        {
          title = "Enqueue",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Enqueue"
              },
              where = "screen"
            }
          }
        },
        {
          title = "Enqueue Shuffled",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Enqueue Shuffled"
              },
              where = "screen"
            }
          }
        },
        {
          title = "Add To Playlist",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Add To Playlist"
              },
              where = "screen"
            }
          }
        },
        {
          title = "Song Info",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Song Info"
              },
              where = "screen"
            }
          }
        },
        {
          title = "Tag Editor",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Tag Editor"
              },
              where = "screen"
            }
          }
        },
        {
          title = "Show Lyrics",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Show Lyrics"
              },
              where = "screen"
            }
          }
        },
        {
          title = "Rating",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Rating"
              },
              where = "screen"
            }
          }
        },
        {
          title = "Delete",
          steps = {
            {
              click = {
                contentDescription = "Menu"
              }
            },
            {
              click = {
                text = "Delete"
              },
              where = "screen"
            }
          }
        }
      }
    }
  }
}
