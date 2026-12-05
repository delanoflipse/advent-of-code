#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct Range {
    long start;
    long end;
};

struct Range *create_range(long start, long end) {
    struct Range *range = malloc(sizeof(struct Range));
    range->start = start;
    range->end = end;
    return range;
}

int ranges_overlap(struct Range *a, struct Range* b) {
    return a->end >= b->start && b->end >= a->start;
}

int is_bigger_range(struct Range *a, struct Range *b) {
    return a->start > b->start;
}

int is_smaller_range(struct Range *a, struct Range *b) {
    return a->end < b->start;
}

long range_length(struct Range *r) {
    long sum = r->end - r->start + 1;
    return sum;
}

void merge_ranges(struct Range *existing, struct Range *toMerge) {
    // printf("Merging ranges: %ld-%ld and %ld-%ld", existing->start, existing->end, toMerge->start, toMerge->end);
    existing->start = existing->start < toMerge->start ? existing->start : toMerge->start;
    existing->end = existing->end > toMerge->end ? existing->end : toMerge->end;
    // printf(" => %ld-%ld\n", existing->start, existing->end);
}

struct SortedList {
    int idx;
    struct Range *range;
    struct SortedList *next;
    struct SortedList *previous;
};

int idx_counter = 0;
struct SortedList *create_node(struct Range *range) {
    struct SortedList *node = malloc(sizeof(struct SortedList));
    node->idx = idx_counter++;
    node->range = range;
    node->next = NULL;
    node->previous = NULL;

    // printf("Created node %d for range %ld-%ld\n", node->idx, range->start, range->end);
    return node;
}

int list_lookup(struct SortedList *node, long *value) {
    if (node == NULL) {
        return 0; // Not found
    }

    struct Range *range = node->range;
    if (range == NULL) {
        printf("Error: Node has no range!\n");
        return 0; // Not found
    }
    
    if (*value >= node->range->start && *value <= node->range->end) {
        return 1; // Found
    } else if (*value < node->range->start) {
        if (node->previous != NULL && *value > node->previous->range->end) {
            return 0; // Not found
        }
        return list_lookup(node->previous, value);
    } else if (*value > node->range->end) {
        if (node->next != NULL && *value < node->next->range->start) {
            return 0; // Not found
        }
        return list_lookup(node->next, value);
    }
}

void merge_left(struct SortedList *node) {
    if (node->previous == NULL) {
        return;
    }

    if (ranges_overlap(node->range, node->previous->range)) {
        // printf("Merging left node %ld-%ld into %ld-%ld\n", node->previous->range->start, node->previous->range->end, node->range->start, node->range->end);
        merge_ranges(node->range, node->previous->range);

        struct SortedList *toDelete = node->previous;
        node->previous = toDelete->previous;
        if (toDelete->previous != NULL) {
            toDelete->previous->next = node;
        }
        free(toDelete->range);
        free(toDelete);

        // Recursively merge left
        merge_left(node);
    }
}

void merge_right(struct SortedList *node) {
    if (node->next == NULL) {
        return;
    }

    if (ranges_overlap(node->range, node->next->range)) {
        // printf("Merging right node %ld-%ld into %ld-%ld\n", node->next->range->start, node->next->range->end, node->range->start, node->range->end);
        merge_ranges(node->range, node->next->range);

        struct SortedList *toDelete = node->next;
        node->next = toDelete->next;
        if (toDelete->next != NULL) {
            toDelete->next->previous = node;
        }
        free(toDelete->range);
        free(toDelete);

        // Recursively merge right
        merge_right(node);
    }
}

void add_range(struct SortedList **node, struct Range *newRange) {
    if (*node == NULL) {
        *node = create_node(newRange);
        return;
    }

    // go to start of list
    struct SortedList *existingNode = *node;

    // Merge ranges
    if (ranges_overlap(existingNode->range, newRange)) {
        // printf("Overlapping ranges found for %d \n", existingNode->idx);
        merge_ranges(existingNode->range, newRange);
        merge_left(existingNode);
        merge_right(existingNode);
        return;
    }

    if (is_bigger_range(newRange, existingNode->range)) {
        // Add right
        if (existingNode->next != NULL && is_smaller_range(newRange, existingNode->next->range)) {
            // printf("Inserting right of %d\n", existingNode->idx);
            struct SortedList *newNode = create_node(newRange);
            struct SortedList *nextNode = existingNode->next;
            newNode->next = nextNode;
            newNode->previous = existingNode;
            existingNode->next = newNode;
            nextNode->previous = newNode;
        } else if (existingNode->next == NULL) {
            // printf("Appending at end after %d\n", existingNode->idx);
            struct SortedList *newNode = create_node(newRange);
            existingNode->next = newNode;
            newNode->previous = existingNode;
        } else {
            add_range(&existingNode->next, newRange);
        }
    } else if (is_smaller_range(newRange, existingNode->range)) {
        // Add left
        if (existingNode->previous != NULL && is_bigger_range(newRange, existingNode->previous->range)) {
            // printf("Inserting left of %d\n", existingNode->idx);
            struct SortedList *newNode = create_node(newRange);
            struct SortedList *prevNode = existingNode->previous;
            newNode->next = existingNode;
            newNode->previous = prevNode;
            existingNode->previous = newNode;
            prevNode->next = newNode;
        } else if (existingNode->previous == NULL) {
            // printf("Prepending at start before %d\n", existingNode->idx);
            struct SortedList *newNode = create_node(newRange);
            newNode->next = existingNode;
            existingNode->previous = newNode;
            *node = newNode; // Update root
        } else {
            add_range(&existingNode->previous, newRange);
        }
    }
}

void print_list(struct SortedList *node) {
    if (node == NULL) {
        return;
    }

    // Go to the leftmost node
    struct SortedList *currentNode = node;
    while (currentNode->previous != NULL) {
        currentNode = currentNode->previous;
    }

    // Print the list from left to right
    while (currentNode != NULL) {
        printf("Range: %ld - %ld\n", currentNode->range->start, currentNode->range->end);
        currentNode = currentNode->next;
    }
}

long long sum_ranges(struct SortedList *node) {
    if (node == NULL) {
        return 0;
    }

    while (node->previous != NULL) {
        node = node->previous;
    }

    long long sum = 0;
    while (node != NULL) {
        sum += range_length(node->range);
        node = node->next;
    }

    return sum;
}

int main() {
    FILE *file = fopen("input.txt", "r");
    // FILE *file = fopen("test.txt", "r");
    // FILE *file = fopen("test2.txt", "r");

    if (file == NULL) {
        perror("Failed to open file");
        return 1;
    }

    char * line = NULL;
    size_t len = 0;
    ssize_t read;

    struct SortedList *root = NULL;
    long fresh_counter = 0;

    while ((read = getline(&line, &len, file)) != -1) {
        if (line[0] == '\n') {
            continue;
        }
        
        char *dash_index = strchr(line, '-');

        if (dash_index != NULL) {
            // Process the line containing a dash
            *dash_index = '\0'; // Replace dash with null terminator to split the string
            char *first_part = line;
            char *second_part = dash_index + 1;
            long num1 = strtol(first_part, NULL, 10);
            long num2 = strtol(second_part, NULL, 10);
            // printf("Range %ld - %ld\n", num1, num2);

            struct Range *newRange = create_range(num1, num2);
            add_range(&root, newRange);
            // printf("\n");
        } else {
            // Process the line without a dash
            long num = strtol(line, NULL, 10);
            // printf("Lookup: %ld\n", num);
            if (list_lookup(root, &num)) {
                fresh_counter++;
            } else {
                // printf("Spoiled!\n");
            }
        }
    }

    fclose(file);

    printf("Fresh count: %ld\n", fresh_counter);

    // print_list(root);
    long long total_fresh = sum_ranges(root);
    printf("Total fresh length: %lld\n", total_fresh);

    return 0;
}