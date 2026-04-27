//
//  EditTaskViewController.m
//  todo_app
//
//  Created by Alaa Ayman on 27/04/2026.
//
#import "EditTaskViewController.h"
#import "Task.h"

@interface EditTaskViewController ()
@property IBOutlet UILabel *tasktitle;
@property IBOutlet UILabel *taskdesc;
@property IBOutlet UILabel *prioritylabel;
@property IBOutlet UITextField *titletextfield;
@property IBOutlet UITextField *desctextfield;
@property IBOutlet UISegmentedControl *prioritySegment;
@property IBOutlet UIButton *saveTaskButton;
@end

@implementation EditTaskViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tap];

    
    self.titletextfield.text = self.task.title;
    self.desctextfield.text = self.task.desc;
    self.prioritySegment.selectedSegmentIndex = self.task.priority;

    [self styleLabels];
    [self styleTitleTextField];
    [self styleDescTextField];
    [self styleSegmentedControl];
    [self styleAddButton];
}

- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

- (void)styleLabels {
    UIFont *labelFont = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    for (UILabel *label in @[self.tasktitle, self.taskdesc, self.prioritylabel]) {
        label.textColor = UIColor.systemIndigoColor;
        label.font = labelFont;
        NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:label.text.uppercaseString];
        [attrStr addAttribute:NSKernAttributeName value:@1.2 range:NSMakeRange(0, attrStr.length)];
        label.attributedText = attrStr;
    }
}

- (void)styleTitleTextField {
    [self applyFieldStyle:self.titletextfield placeholder:@"e.g. Buy groceries"];
}

- (void)styleDescTextField {
    [self applyFieldStyle:self.desctextfield placeholder:@"Add more details..."];
    self.desctextfield.contentVerticalAlignment = UIControlContentVerticalAlignmentTop;
}

- (void)applyFieldStyle:(UITextField *)field placeholder:(NSString *)placeholder {
    field.attributedPlaceholder = [[NSAttributedString alloc] initWithString:placeholder
        attributes:@{
            NSForegroundColorAttributeName: [[UIColor systemIndigoColor] colorWithAlphaComponent:0.3],
            NSFontAttributeName: [UIFont systemFontOfSize:15]
        }];
    field.backgroundColor = UIColor.clearColor;
    field.layer.cornerRadius = 12;
    field.layer.masksToBounds = NO;
    field.layer.borderWidth = 1.5;
    field.layer.borderColor = [[UIColor systemIndigoColor] colorWithAlphaComponent:0.25].CGColor;
    field.font = [UIFont systemFontOfSize:15];
    field.textColor = UIColor.systemIndigoColor;
    field.layer.shadowColor = [[UIColor systemIndigoColor] colorWithAlphaComponent:0.1].CGColor;
    field.layer.shadowOffset = CGSizeMake(0, 3);
    field.layer.shadowRadius = 8;
    field.layer.shadowOpacity = 1.0;
    UIView *pad = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 14, 44)];
    field.leftView = pad;
    field.leftViewMode = UITextFieldViewModeAlways;

    [[NSNotificationCenter defaultCenter] addObserverForName:UITextFieldTextDidBeginEditingNotification
                                                      object:field queue:NSOperationQueue.mainQueue
                                                  usingBlock:^(NSNotification *n) {
        [UIView animateWithDuration:0.2 animations:^{
            field.layer.borderColor = UIColor.systemIndigoColor.CGColor;
            field.layer.borderWidth = 2.0;
        }];
    }];
    [[NSNotificationCenter defaultCenter] addObserverForName:UITextFieldTextDidEndEditingNotification
                                                      object:field queue:NSOperationQueue.mainQueue
                                                  usingBlock:^(NSNotification *n) {
        [UIView animateWithDuration:0.2 animations:^{
            field.layer.borderColor = [[UIColor systemIndigoColor] colorWithAlphaComponent:0.25].CGColor;
            field.layer.borderWidth = 1.5;
        }];
    }];
}

- (void)styleSegmentedControl {
    self.prioritySegment.selectedSegmentTintColor = UIColor.systemIndigoColor;
    self.prioritySegment.backgroundColor = [[UIColor systemIndigoColor] colorWithAlphaComponent:0.1];
    [self.prioritySegment setTitleTextAttributes:@{
        NSForegroundColorAttributeName: UIColor.systemIndigoColor,
        NSFontAttributeName: [UIFont systemFontOfSize:14 weight:UIFontWeightMedium]
    } forState:UIControlStateNormal];
    [self.prioritySegment setTitleTextAttributes:@{
        NSForegroundColorAttributeName: UIColor.whiteColor,
        NSFontAttributeName: [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold]
    } forState:UIControlStateSelected];
}

- (void)styleAddButton {
    self.saveTaskButton.backgroundColor = UIColor.systemIndigoColor;
    self.saveTaskButton.layer.cornerRadius = 14;
    self.saveTaskButton.layer.masksToBounds = NO;
    self.saveTaskButton.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    [self.saveTaskButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.saveTaskButton.layer.shadowColor = [[UIColor systemIndigoColor] colorWithAlphaComponent:0.45].CGColor;
    self.saveTaskButton.layer.shadowOffset = CGSizeMake(0, 5);
    self.saveTaskButton.layer.shadowRadius = 12;
    self.saveTaskButton.layer.shadowOpacity = 1.0;
}

- (IBAction)saveTaskBtn:(id)sender {
    if (self.titletextfield.text.length == 0) {
        [self shakeView:self.titletextfield];
        return;
    }

    // Update the task object
    self.task.title = self.titletextfield.text;
    self.task.desc = self.desctextfield.text;
    self.task.priority = self.prioritySegment.selectedSegmentIndex;

    // Persist — find and replace in NSUserDefaults by taskId
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSArray *existing = [defaults arrayForKey:@"tasks"] ?: @[];
    NSMutableArray *tasks = [existing mutableCopy];
    for (NSInteger i = 0; i < tasks.count; i++) {
        NSDictionary *dict = tasks[i];
        if ([dict[@"taskId"] isEqualToString:self.task.taskId]) {
            tasks[i] = [self.task toDictionary];
            break;
        }
    }
    [defaults setObject:tasks forKey:@"tasks"];

    [self dismissViewControllerAnimated:YES completion:^{
        if (self.onTaskUpdated) {
            self.onTaskUpdated();
        }
    }];
}

- (void)shakeView:(UIView *)view {
    CAKeyframeAnimation *shake = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    shake.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear];
    shake.duration = 0.4;
    shake.values = @[@(-8), @8, @(-6), @6, @(-3), @3, @0];
    [view.layer addAnimation:shake forKey:@"shake"];
    view.layer.borderColor = UIColor.systemRedColor.CGColor;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        view.layer.borderColor = [[UIColor systemIndigoColor] colorWithAlphaComponent:0.25].CGColor;
    });
}

@end
