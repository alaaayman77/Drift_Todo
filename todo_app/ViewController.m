
//
//  ViewController.m
//  todo_app
//
//  Created by Alaa Ayman on 26/04/2026.
//

#import "ViewController.h"
#import "AddTaskViewController.h"
#import "Task.h"
#import "TaskTableViewCell.h"
#import "EditTaskViewController.h"

@interface ViewController ()

@property IBOutlet UILabel *headerlabel1;
@property IBOutlet UILabel *headerlabel2;
@property IBOutlet UISegmentedControl *prioritySegment;
@property (nonatomic, strong) UIButton *addButton;

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UILabel *emptyLabel;
@property (nonatomic, strong) NSMutableArray<Task *> *allTasks;
@property (nonatomic, strong) NSArray<Task *> *filteredTasks;
@property (nonatomic, assign) NSInteger currentFilterIndex;

// Priority section arrays
@property (nonatomic, strong) NSArray<Task *> *highTasks;
@property (nonatomic, strong) NSArray<Task *> *mediumTasks;
@property (nonatomic, strong) NSArray<Task *> *lowTasks;
@property (nonatomic, assign) BOOL isPriorityMode;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];

    self.allTasks = [NSMutableArray array];
    self.currentFilterIndex = 0;

    [self setupAddButton];
    [self setupSearchBar];
    [self setupTableView];
    [self setupEmptyLabel];

    [self.view bringSubviewToFront:self.addButton];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self loadTasks];
}

- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

- (void)setupSearchBar {
    self.searchBar = [[UISearchBar alloc] init];
    self.searchBar.translatesAutoresizingMaskIntoConstraints = NO;
    self.searchBar.placeholder = @"Search tasks...";
    self.searchBar.delegate = self;
    self.searchBar.searchBarStyle = UISearchBarStyleMinimal;
    self.searchBar.tintColor = UIColor.systemIndigoColor;
    [self.view addSubview:self.searchBar];

    [NSLayoutConstraint activateConstraints:@[
        [self.searchBar.topAnchor constraintEqualToAnchor:self.prioritySegment.bottomAnchor constant:8],
        [self.searchBar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:8],
        [self.searchBar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-8],
    ]];
}

- (void)setupAddButton {
    self.addButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.addButton.translatesAutoresizingMaskIntoConstraints = NO;

    UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration
        configurationWithPointSize:22 weight:UIImageSymbolWeightMedium];
    UIImage *plus = [UIImage systemImageNamed:@"plus" withConfiguration:config];
    [self.addButton setImage:plus forState:UIControlStateNormal];
    [self.addButton setTintColor:UIColor.whiteColor];

    self.addButton.backgroundColor = UIColor.systemIndigoColor;
    self.addButton.layer.cornerRadius = 28;
    self.addButton.clipsToBounds = NO;
    self.addButton.layer.masksToBounds = NO;
    self.addButton.layer.shadowColor = [UIColor systemIndigoColor].CGColor;
    self.addButton.layer.shadowOffset = CGSizeMake(0, 5);
    self.addButton.layer.shadowOpacity = 0.45;
    self.addButton.layer.shadowRadius = 12;

    [self.addButton addTarget:self action:@selector(addBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.addButton];

    [NSLayoutConstraint activateConstraints:@[
        [self.addButton.widthAnchor constraintEqualToConstant:56],
        [self.addButton.heightAnchor constraintEqualToConstant:56],
        [self.addButton.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [self.addButton.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-24],
    ]];
}

- (void)setupTableView {
    self.tableView = [[UITableView alloc] init];
    self.tableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.contentInset = UIEdgeInsetsMake(8, 0, 100, 0);
    self.tableView.showsVerticalScrollIndicator = NO;
    [self.tableView registerClass:[TaskTableViewCell class] forCellReuseIdentifier:@"TaskCell"];
    [self.view addSubview:self.tableView];

    [NSLayoutConstraint activateConstraints:@[
        [self.tableView.topAnchor constraintEqualToAnchor:self.searchBar.bottomAnchor constant:4],
        [self.tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.tableView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
    ]];
}

- (void)setupEmptyLabel {
    self.emptyLabel = [[UILabel alloc] init];
    self.emptyLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.emptyLabel.textAlignment = NSTextAlignmentCenter;
    self.emptyLabel.numberOfLines = 0;
    self.emptyLabel.hidden = YES;

    NSString *emoji = @"📋";
    NSString *text = [NSString stringWithFormat:@"%@\nNo tasks here yet", emoji];
    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:text];
    [attr addAttribute:NSFontAttributeName
                 value:[UIFont systemFontOfSize:36]
                 range:NSMakeRange(0, emoji.length)];
    [attr addAttribute:NSFontAttributeName
                 value:[UIFont systemFontOfSize:16 weight:UIFontWeightMedium]
                 range:NSMakeRange(emoji.length + 1, text.length - emoji.length - 1)];
    [attr addAttribute:NSForegroundColorAttributeName
                 value:UIColor.tertiaryLabelColor
                 range:NSMakeRange(emoji.length + 1, text.length - emoji.length - 1)];
    self.emptyLabel.attributedText = attr;

    [self.view addSubview:self.emptyLabel];
    [NSLayoutConstraint activateConstraints:@[
        [self.emptyLabel.centerXAnchor constraintEqualToAnchor:self.tableView.centerXAnchor],
        [self.emptyLabel.centerYAnchor constraintEqualToAnchor:self.tableView.centerYAnchor],
    ]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.addButton.layer.cornerRadius = self.addButton.frame.size.width / 2;
}

// MARK: - Data

- (void)loadTasks {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSArray *raw = [defaults arrayForKey:@"tasks"] ?: @[];
    self.allTasks = [NSMutableArray array];
    for (NSDictionary *dict in raw) {
        [self.allTasks addObject:[Task fromDictionary:dict]];
    }
    [self applyFilter];
}

- (void)saveTasks {
    NSMutableArray *dicts = [NSMutableArray array];
    for (Task *t in self.allTasks) {
        [dicts addObject:[t toDictionary]];
    }
    [[NSUserDefaults standardUserDefaults] setObject:dicts forKey:@"tasks"];
}

- (void)applyFilter {
    NSInteger index = self.currentFilterIndex;
    NSArray<Task *> *segmentFiltered;

    if (index == 0 || index == 4) {
        segmentFiltered = [self.allTasks copy];
    } else if (index == 1) {
        segmentFiltered = [self.allTasks filteredArrayUsingPredicate:
            [NSPredicate predicateWithFormat:@"status == %ld", 0]];
    } else if (index == 2) {
        segmentFiltered = [self.allTasks filteredArrayUsingPredicate:
            [NSPredicate predicateWithFormat:@"status == %ld", 1]];
    } else if (index == 3) {
        segmentFiltered = [self.allTasks filteredArrayUsingPredicate:
            [NSPredicate predicateWithFormat:@"status == %ld", 2]];
    }

    // Apply search on top of segment result
    NSArray<Task *> *searched;
    if (self.searchQuery.length > 0) {
        searched = [segmentFiltered filteredArrayUsingPredicate:
            [NSPredicate predicateWithFormat:
                @"title CONTAINS[cd] %@ OR desc CONTAINS[cd] %@",
                self.searchQuery, self.searchQuery]];
    } else {
        searched = segmentFiltered;
    }

    // Priority mode (index == 4): split into 3 sections — High / Medium / Low
    // Task.priority: 0 = Low, 1 = Medium, 2 = High
    self.isPriorityMode = (index == 4);

    if (self.isPriorityMode) {
        self.highTasks   = [searched filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"priority == %ld", 2]];
        self.mediumTasks = [searched filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"priority == %ld", 1]];
        self.lowTasks    = [searched filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"priority == %ld", 0]];
        self.filteredTasks = searched;
    } else {
        self.filteredTasks = searched;
        self.highTasks = self.mediumTasks = self.lowTasks = nil;
    }

    [self.tableView reloadData];
    self.emptyLabel.hidden = (self.filteredTasks.count > 0);
}

// MARK: - Helpers

/// Returns the correct Task for any index path regardless of mode.
- (Task *)taskForIndexPath:(NSIndexPath *)indexPath {
    if (self.isPriorityMode) {
        NSArray<NSArray<Task *> *> *sections = @[self.highTasks, self.mediumTasks, self.lowTasks];
        return sections[indexPath.section][indexPath.row];
    }
    return self.filteredTasks[indexPath.row];
}

// MARK: - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.isPriorityMode ? 3 : 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.isPriorityMode) {
        NSArray<Task *> *sectionArray = (@[self.highTasks, self.mediumTasks, self.lowTasks])[section];
        return sectionArray.count;
    }
    return self.filteredTasks.count;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    if (!self.isPriorityMode) return nil;

    NSArray<NSString *> *titles = @[@"🔴  High", @"🟡  Medium", @"🟢  Low"];
    NSArray<UIColor *>  *colors = @[UIColor.systemRedColor, UIColor.systemOrangeColor, UIColor.systemGreenColor];

    UIView *header = [[UIView alloc] init];
    header.backgroundColor = UIColor.clearColor;

    UILabel *label = [[UILabel alloc] init];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = titles[section];
    label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    label.textColor = colors[section];
    [header addSubview:label];

    [NSLayoutConstraint activateConstraints:@[
        [label.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:16],
        [label.centerYAnchor constraintEqualToAnchor:header.centerYAnchor],
    ]];

    return header;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return self.isPriorityMode ? 32 : 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    TaskTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"TaskCell" forIndexPath:indexPath];

    Task *task = [self taskForIndexPath:indexPath];
    cell.filterIndex = self.currentFilterIndex;
    [cell configureWithTask:task];

    // Edit
    cell.onEditTapped = ^{
        EditTaskViewController *evc = [self.storyboard instantiateViewControllerWithIdentifier:@"editTaskScreen"];
        evc.task = task;
        evc.modalTransitionStyle = UIModalTransitionStyleFlipHorizontal;
        evc.onTaskUpdated = ^{ [self loadTasks]; };
        [self presentViewController:evc animated:YES completion:nil];
    };

    // Mark In Progress — only moves pending (0) → in progress (1), never back
    cell.onMarkInProgress = ^{
        NSInteger allIndex = [self.allTasks indexOfObject:task];
        if (allIndex != NSNotFound && self.allTasks[allIndex].status == 0) {
            self.allTasks[allIndex].status = 1;
            [self saveTasks];
            [self applyFilter];
        }
    };

    // Mark Done — moves any non-done task → done (2), never back
    cell.onMarkDone = ^{
        NSInteger allIndex = [self.allTasks indexOfObject:task];
        if (allIndex != NSNotFound && self.allTasks[allIndex].status != 2) {
            self.allTasks[allIndex].status = 2;
            [self saveTasks];
            [self applyFilter];
        }
    };

    return cell;
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        Task *taskToDelete = [self taskForIndexPath:indexPath];

        UIAlertController *alert = [UIAlertController
            alertControllerWithTitle:@"Delete Task"
            message:[NSString stringWithFormat:@"Are you sure you want to delete \"%@\"?", taskToDelete.title]
            preferredStyle:UIAlertControllerStyleAlert];

        [alert addAction:[UIAlertAction actionWithTitle:@"Cancel"
                                                  style:UIAlertActionStyleCancel
                                                handler:^(UIAlertAction *action) {
            [tableView setEditing:NO animated:YES];
        }]];

        [alert addAction:[UIAlertAction actionWithTitle:@"Delete"
                                                  style:UIAlertActionStyleDestructive
                                                handler:^(UIAlertAction *action) {
            NSInteger allIndex = [self.allTasks indexOfObject:taskToDelete];
            if (allIndex != NSNotFound) {
                [self.allTasks removeObjectAtIndex:allIndex];
            }
            [self saveTasks];
            [self applyFilter];
        }]];

        [self presentViewController:alert animated:YES completion:nil];
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 90;
}

// MARK: - Actions

- (IBAction)segmentChanged:(UISegmentedControl *)sender {
    self.currentFilterIndex = sender.selectedSegmentIndex;

    BOOL showAdd = (self.currentFilterIndex == 0 || self.currentFilterIndex == 1);
    self.addButton.hidden = !showAdd;
    [UIView animateWithDuration:0.2 animations:^{
        self.addButton.alpha = showAdd ? 1.0 : 0.0;
    }];

    [self applyFilter];
}

- (void)addBtn:(id)sender {
    AddTaskViewController *avc = [self.storyboard instantiateViewControllerWithIdentifier:@"addTaskScreen"];
    avc.modalTransitionStyle = UIModalTransitionStyleFlipHorizontal;
    [self presentViewController:avc animated:YES completion:
        avc.onTaskAdded = ^{
            [self loadTasks];
        }];
}

// MARK: - UISearchBarDelegate

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    self.searchQuery = searchText;
    [self applyFilter];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
}

- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar {
    self.searchQuery = @"";
    searchBar.text = @"";
    [searchBar resignFirstResponder];
    [self applyFilter];
}

@end
