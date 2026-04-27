//
//  TaskTableViewCell.m
//  todo_app
//
//  Created by Alaa Ayman on 27/04/2026.
//
//

#import "TaskTableViewCell.h"
#import "Task.h"

@interface TaskTableViewCell ()
@property (nonatomic, strong) UILabel *inProgressLabel;
@property (nonatomic, strong) UILabel *doneLabel;
@property (nonatomic, assign) NSInteger taskStatus;
@end

@implementation TaskTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self setupCard];
    }
    return self;
}

- (UIButton *)makeCheckboxWithTag:(NSInteger)tag {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.translatesAutoresizingMaskIntoConstraints = NO;
    btn.tag = tag;
    btn.layer.cornerRadius = 12;
    btn.layer.borderWidth = 1.5;
    btn.clipsToBounds = YES;
    return btn;
}

- (UILabel *)makeCheckboxLabelWithText:(NSString *)text color:(UIColor *)color {
    UILabel *lbl = [[UILabel alloc] init];
    lbl.translatesAutoresizingMaskIntoConstraints = NO;
    lbl.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    lbl.text = text;
    lbl.textColor = color;
    return lbl;
}

- (void)setupCard {
    self.cardView = [[UIView alloc] init];
    self.cardView.translatesAutoresizingMaskIntoConstraints = NO;
    self.cardView.backgroundColor = UIColor.systemBackgroundColor;
    self.cardView.layer.cornerRadius = 16;
    self.cardView.layer.masksToBounds = NO;
    self.cardView.layer.shadowColor = [[UIColor systemIndigoColor] colorWithAlphaComponent:0.12].CGColor;
    self.cardView.layer.shadowOffset = CGSizeMake(0, 4);
    self.cardView.layer.shadowRadius = 12;
    self.cardView.layer.shadowOpacity = 1.0;
    [self.contentView addSubview:self.cardView];

    // Left accent bar
    UIView *accentBar = [[UIView alloc] init];
    accentBar.translatesAutoresizingMaskIntoConstraints = NO;
    accentBar.layer.cornerRadius = 2;
    accentBar.tag = 100;
    [self.cardView addSubview:accentBar];

    // Priority icon
    self.priorityIcon = [[UIImageView alloc] init];
    self.priorityIcon.translatesAutoresizingMaskIntoConstraints = NO;
    self.priorityIcon.contentMode = UIViewContentModeScaleAspectFit;
    [self.cardView addSubview:self.priorityIcon];

    // Title label
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    self.titleLabel.textColor = UIColor.labelColor;
    self.titleLabel.numberOfLines = 1;
    [self.cardView addSubview:self.titleLabel];

    // Desc label
    self.descLabel = [[UILabel alloc] init];
    self.descLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.descLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    self.descLabel.textColor = UIColor.secondaryLabelColor;
    self.descLabel.numberOfLines = 2;
    [self.cardView addSubview:self.descLabel];

    // Time label
    self.timeLabel = [[UILabel alloc] init];
    self.timeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.timeLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightRegular];
    self.timeLabel.textColor = UIColor.tertiaryLabelColor;
    [self.cardView addSubview:self.timeLabel];

    // Priority badge
    self.priorityBadge = [[UIView alloc] init];
    self.priorityBadge.translatesAutoresizingMaskIntoConstraints = NO;
    self.priorityBadge.layer.cornerRadius = 10;
    [self.cardView addSubview:self.priorityBadge];

    // Priority dot
    self.priorityDot = [[UIView alloc] init];
    self.priorityDot.translatesAutoresizingMaskIntoConstraints = NO;
    self.priorityDot.layer.cornerRadius = 3;
    [self.priorityBadge addSubview:self.priorityDot];

    self.priorityLabel = [[UILabel alloc] init];
    self.priorityLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.priorityLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
    [self.priorityBadge addSubview:self.priorityLabel];

    // Edit button
    UIButton *editButton = [UIButton buttonWithType:UIButtonTypeSystem];
    editButton.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:18 weight:UIImageSymbolWeightBold];
    UIImage *pencil = [UIImage systemImageNamed:@"pencil" withConfiguration:cfg];
    [editButton setImage:pencil forState:UIControlStateNormal];
    editButton.tintColor = [[UIColor systemIndigoColor] colorWithAlphaComponent:0.8];
    editButton.tag = 200;
    [self.cardView addSubview:editButton];
    [editButton addTarget:self action:@selector(editTapped) forControlEvents:UIControlEventTouchUpInside];

    // ── In Progress checkbox + label ─────────────────────────────
    self.inProgressCheckbox = [self makeCheckboxWithTag:301];
    self.inProgressCheckbox.layer.borderColor = UIColor.systemOrangeColor.CGColor;
    self.inProgressCheckbox.tintColor = UIColor.systemOrangeColor;
    [self.inProgressCheckbox addTarget:self action:@selector(inProgressTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.inProgressCheckbox];

    self.inProgressLabel = [self makeCheckboxLabelWithText:@"In Progress" color:UIColor.systemOrangeColor];
    [self.cardView addSubview:self.inProgressLabel];

    // ── Done checkbox + label ────────────────────────────────────
    self.doneCheckbox = [self makeCheckboxWithTag:302];
    self.doneCheckbox.layer.borderColor = UIColor.systemGreenColor.CGColor;
    self.doneCheckbox.tintColor = UIColor.systemGreenColor;
    [self.doneCheckbox addTarget:self action:@selector(doneTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.doneCheckbox];

    self.doneLabel = [self makeCheckboxLabelWithText:@"Done" color:UIColor.systemGreenColor];
    [self.cardView addSubview:self.doneLabel];

    // ── Constraints ──────────────────────────────────────────────
    [NSLayoutConstraint activateConstraints:@[
        // Card
        [self.cardView.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:6],
        [self.cardView.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-6],
        [self.cardView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [self.cardView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],

        // Accent bar
        [accentBar.leadingAnchor constraintEqualToAnchor:self.cardView.leadingAnchor constant:14],
        [accentBar.topAnchor constraintEqualToAnchor:self.cardView.topAnchor constant:16],
        [accentBar.bottomAnchor constraintEqualToAnchor:self.cardView.bottomAnchor constant:-16],
        [accentBar.widthAnchor constraintEqualToConstant:3.5],

        // Priority icon
        [self.priorityIcon.leadingAnchor constraintEqualToAnchor:accentBar.trailingAnchor constant:10],
        [self.priorityIcon.centerYAnchor constraintEqualToAnchor:self.cardView.centerYAnchor],
        [self.priorityIcon.widthAnchor constraintEqualToConstant:32],
        [self.priorityIcon.heightAnchor constraintEqualToConstant:32],

        // Title
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.priorityIcon.trailingAnchor constant:10],
        [self.titleLabel.topAnchor constraintEqualToAnchor:self.cardView.topAnchor constant:16],
        [self.titleLabel.trailingAnchor constraintEqualToAnchor:self.priorityBadge.leadingAnchor constant:-8],

        // Desc
        [self.descLabel.leadingAnchor constraintEqualToAnchor:self.priorityIcon.trailingAnchor constant:10],
        [self.descLabel.topAnchor constraintEqualToAnchor:self.titleLabel.bottomAnchor constant:4],
        [self.descLabel.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-14],

        // Time
        [self.timeLabel.leadingAnchor constraintEqualToAnchor:self.priorityIcon.trailingAnchor constant:10],
        [self.timeLabel.topAnchor constraintEqualToAnchor:self.descLabel.bottomAnchor constant:6],
        [self.timeLabel.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-14],
        [self.timeLabel.bottomAnchor constraintEqualToAnchor:self.cardView.bottomAnchor constant:-40],

        // Priority badge
        [self.priorityBadge.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-14],
        [self.priorityBadge.topAnchor constraintEqualToAnchor:self.cardView.topAnchor constant:14],
        [self.priorityBadge.heightAnchor constraintEqualToConstant:22],

        // Priority dot
        [self.priorityDot.leadingAnchor constraintEqualToAnchor:self.priorityBadge.leadingAnchor constant:8],
        [self.priorityDot.centerYAnchor constraintEqualToAnchor:self.priorityBadge.centerYAnchor],
        [self.priorityDot.widthAnchor constraintEqualToConstant:6],
        [self.priorityDot.heightAnchor constraintEqualToConstant:6],

        // Priority label
        [self.priorityLabel.leadingAnchor constraintEqualToAnchor:self.priorityDot.trailingAnchor constant:5],
        [self.priorityLabel.trailingAnchor constraintEqualToAnchor:self.priorityBadge.trailingAnchor constant:-8],
        [self.priorityLabel.centerYAnchor constraintEqualToAnchor:self.priorityBadge.centerYAnchor],

        // Edit button
        [editButton.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-12],
        [editButton.bottomAnchor constraintEqualToAnchor:self.cardView.bottomAnchor constant:-8],
        [editButton.widthAnchor constraintEqualToConstant:28],
        [editButton.heightAnchor constraintEqualToConstant:28],

        // In Progress checkbox
        [self.inProgressCheckbox.leadingAnchor constraintEqualToAnchor:self.priorityIcon.trailingAnchor constant:10],
        [self.inProgressCheckbox.bottomAnchor constraintEqualToAnchor:self.cardView.bottomAnchor constant:-10],
        [self.inProgressCheckbox.widthAnchor constraintEqualToConstant:24],
        [self.inProgressCheckbox.heightAnchor constraintEqualToConstant:24],

        // In Progress label
        [self.inProgressLabel.leadingAnchor constraintEqualToAnchor:self.inProgressCheckbox.trailingAnchor constant:5],
        [self.inProgressLabel.centerYAnchor constraintEqualToAnchor:self.inProgressCheckbox.centerYAnchor],

        // Done checkbox — after the inProgress label with a gap
        [self.doneCheckbox.leadingAnchor constraintEqualToAnchor:self.inProgressLabel.trailingAnchor constant:14],
        [self.doneCheckbox.bottomAnchor constraintEqualToAnchor:self.cardView.bottomAnchor constant:-10],
        [self.doneCheckbox.widthAnchor constraintEqualToConstant:24],
        [self.doneCheckbox.heightAnchor constraintEqualToConstant:24],

        // Done label
        [self.doneLabel.leadingAnchor constraintEqualToAnchor:self.doneCheckbox.trailingAnchor constant:5],
        [self.doneLabel.centerYAnchor constraintEqualToAnchor:self.doneCheckbox.centerYAnchor],
    ]];
}

// ── Configure ────────────────────────────────────────────────────────────────

- (void)configureWithTask:(Task *)task {
    self.taskStatus = task.status;

    self.titleLabel.text = task.title;
    self.descLabel.text = (task.desc.length > 0) ? task.desc : @"No description";
    self.descLabel.textColor = (task.desc.length > 0)
        ? UIColor.secondaryLabelColor
        : [[UIColor secondaryLabelColor] colorWithAlphaComponent:0.5];

    if (task.createdAt) {
        NSDateFormatter *fmt = [[NSDateFormatter alloc] init];
        fmt.dateFormat = @"MMM d, h:mm a";
        self.timeLabel.text = [fmt stringFromDate:task.createdAt];
    } else {
        self.timeLabel.text = @"";
    }

    UIColor *color;
    NSString *label;
    NSString *iconName;
    switch (task.priority) {
        case 0:  color = UIColor.systemGreenColor;  label = @"Low";    iconName = @"low";    break;
        case 2:  color = UIColor.systemRedColor;    label = @"High";   iconName = @"high";   break;
        default: color = UIColor.systemOrangeColor; label = @"Medium"; iconName = @"medium"; break;
    }

    self.priorityIcon.image = [UIImage imageNamed:iconName];
    self.priorityIcon.tintColor = nil;

    UIView *accentBar = [self.cardView viewWithTag:100];
    accentBar.backgroundColor = color;
    self.priorityBadge.backgroundColor = [color colorWithAlphaComponent:0.12];
    self.priorityDot.backgroundColor = color;
    self.priorityLabel.text = label;
    self.priorityLabel.textColor = color;
    self.cardView.layer.borderWidth = 0.5;
    self.cardView.layer.borderColor = [color colorWithAlphaComponent:0.2].CGColor;

    // ── Checkbox visibility ──────────────────────────────────────
    // Tab 0/1 (All/Pending): both visible, forward-only (can't uncheck)
    // Tab 2 (In Progress):   done only
    // Tab 3 (Done):          none
    BOOL isDoneTab       = (self.filterIndex == 3);
    BOOL isInProgressTab = (self.filterIndex == 2);

    self.inProgressCheckbox.hidden = isDoneTab || isInProgressTab;
    self.inProgressLabel.hidden    = isDoneTab || isInProgressTab;
    self.doneCheckbox.hidden       = isDoneTab;
    self.doneLabel.hidden          = isDoneTab;

    // ── Checkbox appearance ──────────────────────────────────────
    [self styleCheckbox:self.inProgressCheckbox
                checked:(task.status == 1)
            checkedColor:UIColor.systemOrangeColor
        checkedSFSymbol:@"clock.fill"
      uncheckedSFSymbol:@"clock"];

    [self styleCheckbox:self.doneCheckbox
                checked:(task.status == 2)
            checkedColor:UIColor.systemGreenColor
        checkedSFSymbol:@"checkmark.circle.fill"
      uncheckedSFSymbol:@"circle"];

    // ── Lock logic ───────────────────────────────────────────────
    // Once a task is In Progress (status==1): inProgress is frozen,
    // only Done can advance it.
    // Once Done (status==2): both are frozen (done tab hides them anyway).
    // In the dedicated In Progress tab the inProgress checkbox is already
    // hidden; only Done is shown and it is always enabled there.
    BOOL taskIsInProgress = (task.status == 1);
    BOOL taskIsDone       = (task.status == 2);

    self.inProgressCheckbox.userInteractionEnabled = !taskIsInProgress && !taskIsDone;
    self.doneCheckbox.userInteractionEnabled       = !taskIsDone;

    // Dim the locked in-progress checkbox so the user gets visual feedback
    self.inProgressCheckbox.alpha = (taskIsInProgress || taskIsDone) ? 0.45 : 1.0;
}

- (void)styleCheckbox:(UIButton *)btn
              checked:(BOOL)checked
          checkedColor:(UIColor *)checkedColor
       checkedSFSymbol:(NSString *)checkedSymbol
     uncheckedSFSymbol:(NSString *)uncheckedSymbol {

    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration
        configurationWithPointSize:18 weight:UIImageSymbolWeightMedium];
    NSString *sym = checked ? checkedSymbol : uncheckedSymbol;
    UIImage *img  = [UIImage systemImageNamed:sym withConfiguration:cfg];

    [btn setImage:img forState:UIControlStateNormal];
    btn.tintColor         = checked ? checkedColor : UIColor.systemGrayColor;
    btn.layer.borderColor = checked ? checkedColor.CGColor : UIColor.systemGray3Color.CGColor;
    btn.backgroundColor   = checked ? [checkedColor colorWithAlphaComponent:0.1] : UIColor.clearColor;
}

// ── Actions ──────────────────────────────────────────────────────────────────

- (void)inProgressTapped {
    // Guard: only fire when not already locked (belt-and-suspenders)
    if (self.taskStatus == 1 || self.taskStatus == 2) return;
    if (self.onMarkInProgress) self.onMarkInProgress();
}

- (void)doneTapped {
    if (self.taskStatus == 2) return;
    if (self.onMarkDone) self.onMarkDone();
}

- (void)editTapped {
    if (self.onEditTapped) self.onEditTapped();
}

@end
