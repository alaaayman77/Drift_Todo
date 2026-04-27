//
//  TaskTableViewCell.h
//  todo_app
//
//  Created by Alaa Ayman on 27/04/2026.
//

#import <UIKit/UIKit.h>
#import "Task.h"
NS_ASSUME_NONNULL_BEGIN

@interface TaskTableViewCell : UITableViewCell
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UIView *priorityBadge;
@property (nonatomic, strong) UILabel *priorityLabel;
@property (nonatomic, strong) UIView *priorityDot;
@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) UIImageView *priorityIcon;

// Checkboxes
@property (nonatomic, strong) UIButton *inProgressCheckbox;
@property (nonatomic, strong) UIButton *doneCheckbox;

// Filter context: 0=All/Pending, 1=All, 2=InProgress, 3=Done, 4=priority
@property (nonatomic, assign) NSInteger filterIndex;

@property (nonatomic, copy) void (^onEditTapped)(void);
@property (nonatomic, copy) void (^onMarkInProgress)(void);
@property (nonatomic, copy) void (^onMarkDone)(void);

- (void)configureWithTask:(Task *)task;
@end

NS_ASSUME_NONNULL_END
