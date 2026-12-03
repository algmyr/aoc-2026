#import <Foundation/Foundation.h>
#include <stdio.h>

char **read_grid(size_t *width, size_t *height) {
  char **grid = malloc(1024 * sizeof(char *));  // Overallocate, can't be arsed.
  char *line = NULL;
  size_t len = 0;
  ssize_t nread;

  *height = 0;
  *width = 0;

  while ((nread = getline(&line, &len, stdin)) != -1) {
    while (nread > 0 && line[nread - 1] == '\n') {
      line[--nread] = '\0';
    }
    grid[*height] = strdup(line);
    (*height)++;
    if (nread > *width) {
      *width = nread;
    }
  }
  grid = realloc(grid, (*height) * sizeof(char *));
  return grid;
}

void free_grid(char **grid, size_t height) {
  for (size_t i = 0; i < height; i++) {
    free(grid[i]);
  }
  free(grid);
}

@interface Grid : NSObject {
  char **grid;
  size_t width;
  size_t height;
}
- (char)x:(int)x y:(int)y;
- (id)initFromStdin;
- (int)width;
- (int)height;
@end

@implementation Grid
- (id)initFromStdin {
  size_t w, h;
  char **c = read_grid(&w, &h);
  self = [super init];
  if (self) {
    grid = c;
    width = w;
    height = h;
  }
  return self;
}

- (char)x:(int)x y:(int)y {
  if (x < 0 || x >= width || y < 0 || y >= height) {
    return '.';
  }
  return grid[y][x];
}

- (void)dealloc {
  free_grid(grid, height);
  [super dealloc];
}

- (int)width {
  return width;
}
- (int)height {
  return height;
}
@end

int main(int argc, const char *argv[]) {
  NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];

  Grid *grid = [[[Grid alloc] initFromStdin] autorelease];

  int grid_points = 0;
  int *tree_x = malloc(grid.width * grid.height * sizeof(int));
  int *tree_y = malloc(grid.width * grid.height * sizeof(int));
  for (size_t y = 0; y < grid.height; y++) {
    for (size_t x = 0; x < grid.width; x++) {
      if ([grid x:x y:y] == '#') {
        tree_x[grid_points] = x;
        tree_y[grid_points] = y;
        grid_points++;
      }
    }
  }

  int part1 = 0;
  for (size_t i = 0; i < grid_points; i++) {
    int x = tree_x[i];
    int y = tree_y[i];
    for (size_t size = 2; y + size < grid.height && x + size < grid.width; size++) {
      if ([grid x:x y:y] == '#' &&         //
          [grid x:x + size y:y] == '#' &&  //
          [grid x:x y:y + size] == '#' &&  //
          [grid x:x + size y:y + size] == '#') {
        part1++;
      }
    }
  }
  printf("Part 1: %d\n", part1);

  int part2 = 0;
  for (size_t i = 0; i < grid_points; i++) {
    int x0 = tree_x[i];
    int y0 = tree_y[i];
    if ([grid x:x0 y:y0] != '#') continue;
    for (size_t j = i + 1; j < grid_points; j++) {
      int x1 = tree_x[j];
      int y1 = tree_y[j];
      if ([grid x:x1 y:y1] != '#') continue;
      int dx = x1 - x0;
      int dy = y1 - y0;
      if (dx <= 0) continue;
      int x2 = x0 - dy;
      int y2 = y0 + dx;
      int x3 = x0 + dx - dy;
      int y3 = y0 + dy + dx;
      if ([grid x:x2 y:y2] == '#' && [grid x:x3 y:y3] == '#') {
        part2++;
      }
    }
  }
  printf("Part 2: %d\n", part2);

  free(tree_x);
  free(tree_y);
  [pool drain];
  return 0;
}
